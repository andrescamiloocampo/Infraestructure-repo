# ========= ECS Cluster =========
resource "aws_ecs_cluster" "cluster" {
  name = "${var.env}-cluster"
}

# ========= IAM role para las tareas =========
resource "aws_iam_role" "ecs_task_execution" {
  name = "${var.env}-ecs-task-exec-role"
  assume_role_policy = data.aws_iam_policy_document.ecs_task_execution_assume.json
}

data "aws_iam_policy_document" "ecs_task_execution_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals { 
      type        = "Service"  
      identifiers = ["ecs-tasks.amazonaws.com"] 
    }
  }
}

resource "aws_iam_role_policy_attachment" "ecs_task_execution_attach" {
  role       = aws_iam_role.ecs_task_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# ========= Task Definition Users =========
resource "aws_ecs_task_definition" "task_users" {
  family                   = "users-task"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "512"
  memory                   = "1024"
  execution_role_arn       = aws_iam_role.ecs_task_execution.arn

  container_definitions = jsonencode([
    {
      name      = "users"
      image     = var.users_image
      portMappings = [{ containerPort = 8080, protocol = "tcp" }]
      environment = [
        { name = "DB_URL", value = "jdbc:mysql://${aws_db_instance.rds.address}:3306" },
        { name = "SECRET_KEY", value = random_password.jwt.result }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"        = "/ecs/${var.env}-users"
          "awslogs-region"       = var.region
          "awslogs-stream-prefix" = "ecs"
        }
      }
    }
  ])
}

# ========= Task Definition Plaza =========
resource "aws_ecs_task_definition" "task_plaza" {
  family                   = "plaza-task"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "512"
  memory                   = "1024"
  execution_role_arn       = aws_iam_role.ecs_task_execution.arn

  container_definitions = jsonencode([
    {
      name      = "plaza"
      image     = var.plaza_image
      portMappings = [{ containerPort = 8080, protocol = "tcp" }]
      environment = [
        { name = "DB_URL", value = "jdbc:mysql://${aws_db_instance.rds.address}:3306" },
        { name = "PLAZA_SERVICE", value = "http://${var.host_plaza}/api/v1" }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"        = "/ecs/${var.env}-plaza"
          "awslogs-region"       = var.region
          "awslogs-stream-prefix" = "ecs"
        }
      }
    }
  ])
}

# ========= Task Definition Traceability (Mongo Atlas) =========
resource "aws_ecs_task_definition" "task_trace" {
  family                   = "trace-task"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "512"
  memory                   = "1024"
  execution_role_arn       = aws_iam_role.ecs_task_execution.arn

  container_definitions = jsonencode([
    {
      name      = "trace"
      image     = var.traceability_image
      portMappings = [{ containerPort = 8080, protocol = "tcp" }]
      secrets = [
        {
          name      = "MONGO_DB_URL"
          valueFrom = aws_ssm_parameter.mongo_url.arn
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"        = "/ecs/${var.env}-trace"
          "awslogs-region"       = var.region
          "awslogs-stream-prefix" = "ecs"
        }
      }
    }
  ])
}

# ========= Servicios ECS =========
resource "aws_ecs_service" "svc_users" {
  name            = "users-svc"
  cluster         = aws_ecs_cluster.cluster.id
  task_definition = aws_ecs_task_definition.task_users.arn
  launch_type     = "FARGATE"
  desired_count   = 2
  network_configuration {
    subnets         = [for s in aws_subnet.private : s.id]
    security_groups = [aws_security_group.ecs_sg.id]
    assign_public_ip = false
  }
  load_balancer {
    target_group_arn = aws_lb_target_group.tg_users.arn
    container_name   = "users"
    container_port   = 8080
  }
  depends_on = [aws_lb_listener.http]
}

resource "aws_ecs_service" "svc_plaza" {
  name            = "plaza-svc"
  cluster         = aws_ecs_cluster.cluster.id
  task_definition = aws_ecs_task_definition.task_plaza.arn
  launch_type     = "FARGATE"
  desired_count   = 2
  network_configuration {
    subnets         = [for s in aws_subnet.private : s.id]
    security_groups = [aws_security_group.ecs_sg.id]
    assign_public_ip = false
  }
  load_balancer {
    target_group_arn = aws_lb_target_group.tg_plaza.arn
    container_name   = "plaza"
    container_port   = 8080
  }
  depends_on = [aws_lb_listener.http]
}

resource "aws_ecs_service" "svc_trace" {
  name            = "trace-svc"
  cluster         = aws_ecs_cluster.cluster.id
  task_definition = aws_ecs_task_definition.task_trace.arn
  launch_type     = "FARGATE"
  desired_count   = 2
  network_configuration {
    subnets         = [for s in aws_subnet.private : s.id]
    security_groups = [aws_security_group.ecs_sg.id]
    assign_public_ip = false
  }
  load_balancer {
    target_group_arn = aws_lb_target_group.tg_traceability.arn
    container_name   = "trace"
    container_port   = 8080
  }
  depends_on = [aws_lb_listener.http]
}

# ========= Generador de SECRET_KEY =========
resource "random_password" "jwt" {
  length  = 32
  special = true
}
