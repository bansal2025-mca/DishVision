terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
}
provider "aws" {
  region = var.region
}

# resource "tls_private_key" "dishvision" {
#   algorithm = "RSA"
#   rsa_bits  = 4096
# }
# resource "aws_key_pair" "dishvision" {
#   key_name   = "dishvision-key"
#   public_key = tls_private_key.dishvision.public_key_openssh
# }
# resource "local_sensitive_file" "pem" {
#   content         = tls_private_key.dishvision.private_key_pem
#   filename        = "${path.module}/dishvision-key.pem"
#   file_permission = "0400"
# }

resource "aws_key_pair" "dishvision" {
  key_name   = "dishvision-key"
  public_key = file("${path.module}/dishvision-key-new.pub")
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

resource "aws_security_group" "dishvision" {
  name        = "dishvision-sg"
  description = "Allow HTTP"

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "dishvision" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.dishvision.id]

  key_name = aws_key_pair.dishvision.key_name

  user_data = <<-EOF
    #!/bin/bash
    apt-get update -y
    apt-get install -y docker.io
    systemctl enable --now docker
    docker run -d --name dishvision-app --restart unless-stopped \
      -p 80:5000 \
      -e GROQ_API_KEY='${var.groq_api_key}' \
      ${var.docker_image}
  EOF

  user_data_replace_on_change = true

  tags = {
    Name = "dishvision-server"
  }
}
resource "aws_eip" "dishvision" {
  instance = aws_instance.dishvision.id
  domain   = "vpc"
}
