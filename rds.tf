resource "aws_db_subnet_group" "rds_subnet" {
  name       = "${var.env}-rds-subnet"
  subnet_ids = [for s in aws_subnet.private : s.id]

  tags = { Name = "${var.env}-rds-subnet" }
}

resource "aws_db_instance" "rds" {
  identifier              = "${var.env}-mysql"
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"
  allocated_storage       = 20
  username                = "root"
  password                = "12345678"
  skip_final_snapshot     = true
  vpc_security_group_ids  = [aws_security_group.rds_sg.id]
  db_subnet_group_name    = aws_db_subnet_group.rds_subnet.name
  publicly_accessible     = true

  tags = { Name = "${var.env}-rds" }
}


resource "time_sleep" "wait_for_rds" {
  depends_on = [aws_db_instance.rds]
  create_duration = "60s" 
}

resource "null_resource" "create_databases" {
  depends_on = [time_sleep.wait_for_rds]

  provisioner "local-exec" {
    command = <<EOT
      mysql -h ${aws_db_instance.rds.address} -P 3306 -u root -p '12345678' \
        -e "CREATE DATABASE IF NOT EXISTS plaza; CREATE DATABASE IF NOT EXISTS users;"
    EOT
  }
}
