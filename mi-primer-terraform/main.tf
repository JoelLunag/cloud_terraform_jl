#configuracion basica de terraform
terraform {
  required_version = ">= 1.8.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

#configuracion del provider aws 

provider "aws" {
    #region
  region = "us-east-1"

}

#grupo de seguridad con reglas de entrada SSH y HTTP

data "aws_vpc" "default" {
  default = true
}
resource "aws_security_group" "web_sg" {
    
    name        = "terraform-web-sg"
    description = "Grupo de seguridad para el Servidor Web"
    vpc_id      = data.aws_vpc.default.id

}

# reglas de entrada para SSH
resource "aws_vpc_security_group_ingress_rule" "ssh" {
    security_group_id = aws_security_group.web_sg.id
    description       = "Permitir acceso SSH desde cualquier direccion IP"
    cidr_ipv4         = "0.0.0.0/0"
    ip_protocol       = "tcp"
    from_port         = 22
    to_port           = 22
}

# reglas de entrada para HTTP
resource "aws_vpc_security_group_ingress_rule" "http" {
    security_group_id = aws_security_group.web_sg.id
    description       = "Permitir acceso HTTP desde cualquier direccion IP"
    cidr_ipv4         = "0.0.0.0/0"
    ip_protocol       = "tcp"
    from_port         = 80
    to_port           = 80
}

#ahora agregamos una regla de salida a internet 

resource "aws_vpc_security_group_egress_rule" "internet" {
    security_group_id = aws_security_group.web_sg.id
    description = "Permitir salida a internet"
    cidr_ipv4 = "0.0.0.0/0"
    ip_protocol = "tcp"
    from_port = 0
    to_port = 65535
}
#configuracion de la instacia ec2

resource "aws_instance" "Servidor_Web"{
    #declaramos variables para la instancia 
    ami ="ami-01edba92f9036f76e"
    instance_type = "t2.medium"
    tags = {
        Name = "Mi Servidor Web 2"
    }
    key_name = "mi_par_claves"
    associate_public_ip_address = true
    vpc_security_group_ids = [aws_security_group.web_sg.id]
}

resource "aws_db_instance" "default" {
  allocated_storage    = 20
  db_name              = "midatabase"
  engine               = "postgres"
  engine_version       = "16"
  instance_class       = "db.t3.micro"
  username             = "adminpostgres"
  password             = "PasswordSeguro123!"
  parameter_group_name = "default.postgres16"
  skip_final_snapshot  = true
}


resource "aws_s3_bucket" "mi_bucket" {
  bucket = "mi-bucket-unico-global-123456" # El nombre debe ser único a nivel global

  tags = {
    Environment = "Dev"
    Proyecto    = "Demo"
  }
}

#impresion de salidas Outputs\

output "instancia_id" {
    value = aws_instance.Servidor_Web.id
}

output "ip_publica"{
    value = aws_instance.Servidor_Web.public_ip
}