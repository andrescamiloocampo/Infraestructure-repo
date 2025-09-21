variable "region" {
  type    = string
  default = "us-east-1"
}

variable "vpc_cidr" { default = "10.0.0.0/16" }
variable "public_subnets" {
  type = list(string)
  default = ["10.0.1.0/24","10.0.2.0/24"]
}
variable "private_subnets" {
  type = list(string)
  default = ["10.0.101.0/24","10.0.102.0/24"]
}

# ECR repository urls para cada servicio (full repo URI: <account>.dkr.ecr.region.amazonaws.com/name:tag)
variable "users_image" { 
    type = string
    default = "838907923077.dkr.ecr.us-east-1.amazonaws.com/users:latest"
} 
variable "plaza_image" { 
    type = string 
    default = "838907923077.dkr.ecr.us-east-1.amazonaws.com/plaza:latest"
} 
variable "traceability_image" { 
    type = string 
    default = "838907923077.dkr.ecr.us-east-1.amazonaws.com/traceability:latest"
} 

# Nombres de host esperados (host-header) para ALB routing
variable "host_users" { 
    type = string 
    default = "users.example.com" 
}

variable "host_plaza" { 
    type = string 
    default = "plaza.example.com" 
}

variable "host_traceability" { 
    type = string 
    default = "traceability.example.com" 
}

# Contraseñas
variable "rds_master_password" { 
    type = string 
    default = "1234"
}
variable "docdb_master_password" { type = string }

# VPC Endpoint (opcional) y Certificate ARN
variable "certificate_arn" { 
    type = string 
    default = "" 
}

# Twilio: solo necesario guardar keys en SSM
variable "twilio_account_sid" { 
    type = string 
    default = "" 
}

variable "twilio_auth_token"  { 
    type = string 
    default = "" 
}

variable "twilio_phone_number" { 
    type = string 
    default = "" 
}

# Otros
variable "env" { 
    type = string 
    default = "dev" 
}
