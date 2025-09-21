resource "aws_ssm_parameter" "rds_db_url" {
  name  = "/${var.env}/DB_URL"
  type  = "String"
  value = "jdbc:mysql://${aws_db_instance.rds.address}:3306"
}

resource "aws_ssm_parameter" "mongo_url" {
  name  = "/services/traceability/mongo_url"
  type  = "SecureString"
  value = "mongodb+srv://ocamporamirezandrescamilo846:1234@cluster0.8oc7vpo.mongodb.net/?retryWrites=true&w=majority&appName=Cluster0"
}

resource "aws_ssm_parameter" "twilio_sid" {
  name = "/${var.env}/TWILIO_ACCOUNT_SID"
  type = "SecureString"
  value = var.twilio_account_sid
}

resource "aws_ssm_parameter" "twilio_token" {
  name = "/${var.env}/TWILIO_AUTH_TOKEN"
  type = "SecureString"
  value = var.twilio_auth_token
}
