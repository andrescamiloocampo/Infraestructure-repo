resource "aws_lb" "app_alb" {
  name               = "${var.env}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = [for s in aws_subnet.public : s.id]
  enable_deletion_protection = false
  tags = { Name = "${var.env}-alb" }
}

# Target groups - cada microservicio escucha en 8080
resource "aws_lb_target_group" "tg_users" {
  name        = "${var.env}-tg-users"
  port        = 8080
  protocol    = "HTTP"
  vpc_id      = aws_vpc.main.id
  target_type = "ip" # 👈 necesario para ECS con awsvpc/Fargate

  health_check {
    path     = "/api/v1/health"
    matcher  = "200-399"
    interval = 30
  }
}

resource "aws_lb_target_group" "tg_plaza" {
  name        = "${var.env}-tg-plaza"
  port        = 8080
  protocol    = "HTTP"
  vpc_id      = aws_vpc.main.id
  target_type = "ip" # 👈 necesario

  health_check {
    path     = "/api/v1/health"
    matcher  = "200-399"
    interval = 30
  }
}

resource "aws_lb_target_group" "tg_traceability" {
  name        = "${var.env}-tg-trace"
  port        = 8080
  protocol    = "HTTP"
  vpc_id      = aws_vpc.main.id
  target_type = "ip" # 👈 necesario

  health_check {
    path     = "/api/v1/health"
    matcher  = "200-399"
    interval = 30
  }
}

# Listener (HTTP 80)
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.app_alb.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type = "fixed-response"
    fixed_response {
      content_type = "text/plain"
      message_body = "Not Found"
      status_code  = "404"
    }
  }
}

# Host-based listener rules
resource "aws_lb_listener_rule" "rule_users" {
  listener_arn = aws_lb_listener.http.arn
  priority     = 10

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tg_users.arn
  }

  condition {
    host_header { values = [var.host_users] }
  }

  condition {
    path_pattern { values = ["/api/v1/*"] }
  }
}

resource "aws_lb_listener_rule" "rule_plaza" {
  listener_arn = aws_lb_listener.http.arn
  priority     = 11

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tg_plaza.arn
  }

  condition {
    host_header { values = [var.host_plaza] }
  }

  condition {
    path_pattern { values = ["/api/v1/*"] }
  }
}

resource "aws_lb_listener_rule" "rule_trace" {
  listener_arn = aws_lb_listener.http.arn
  priority     = 12

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tg_traceability.arn
  }

  condition {
    host_header { values = [var.host_traceability] }
  }

  condition {
    path_pattern { values = ["/api/v1/*"] }
  }
}
