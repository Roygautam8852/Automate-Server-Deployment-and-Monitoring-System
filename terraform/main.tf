terraform {
  required_version = ">= 1.3.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "Automated Server Deployment and Monitoring System"
      CourseCode  = "INT333"
      StudentName = "Gautam Kumar"
      RegNo       = "12307749"
      Environment = var.environment
    }
  }
}

# -------------------------------------------------------------
# VPC and Networking Setup
# -------------------------------------------------------------
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.project_name}-vpc"
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-igw"
  }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "${var.aws_region}a"

  tags = {
    Name = "${var.project_name}-public-subnet"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "${var.project_name}-public-rt"
  }
}

resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# -------------------------------------------------------------
# SSH Key Pair
# -------------------------------------------------------------
resource "aws_key_pair" "deployer" {
  key_name   = var.key_name
  public_key = fileexists(pathexpand(var.public_key_path)) ? file(pathexpand(var.public_key_path)) : "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGautamDefaultDevOpsKeyFakePlaceholderForValidation gautam@devops"
  
  lifecycle {
    ignore_changes = [public_key]
  }
}

# -------------------------------------------------------------
# Security Groups
# -------------------------------------------------------------
# Controller SG: Allows SSH and Nagios Web UI from Admin
resource "aws_security_group" "controller_sg" {
  name        = "${var.project_name}-controller-sg"
  description = "Security Group for Ansible & Nagios Controller"
  vpc_id      = aws_vpc.main.id

  # SSH Access
  ingress {
    description = "SSH from Admin"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_ip_cidr]
  }

  # Nagios Core Web UI
  ingress {
    description = "Nagios Web UI Dashboard"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [var.admin_ip_cidr]
  }

  # Outbound rules - unrestricted Internet access
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-controller-sg"
  }
}

# Web Server SG: Allows HTTP from Internet, SSH & NRPE from Controller
resource "aws_security_group" "web_sg" {
  name        = "${var.project_name}-web-sg"
  description = "Security Group for Nginx Web Server"
  vpc_id      = aws_vpc.main.id

  # Public HTTP Web Access
  ingress {
    description = "HTTP Public Web Traffic"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # SSH from Controller (and Admin for direct troubleshooting)
  ingress {
    description     = "SSH from Controller Server"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.controller_sg.id]
  }

  ingress {
    description = "SSH from Admin direct"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_ip_cidr]
  }

  # Nagios NRPE (Port 5666) specifically from Controller Server
  ingress {
    description     = "Nagios NRPE monitoring from Controller"
    from_port       = 5666
    to_port         = 5666
    protocol        = "tcp"
    security_groups = [aws_security_group.controller_sg.id]
  }

  # ICMP Ping from Controller
  ingress {
    description     = "ICMP Echo from Controller"
    from_port       = -1
    to_port         = -1
    protocol        = "icmp"
    security_groups = [aws_security_group.controller_sg.id]
  }

  # Outbound rules - unrestricted Internet access for package installs
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-web-sg"
  }
}

# -------------------------------------------------------------
# AMI Lookup for Ubuntu 22.04 LTS
# -------------------------------------------------------------
data "aws_ami" "ubuntu" {
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["099720109477"] # Canonical official AWS account ID
}

# -------------------------------------------------------------
# EC2 Instances
# -------------------------------------------------------------
# Instance 1: Controller Server (Ansible + Nagios Core)
resource "aws_instance" "controller" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.controller_instance_type
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.controller_sg.id]
  key_name               = aws_key_pair.deployer.key_name

  root_block_device {
    volume_size           = 20
    volume_type           = "gp3"
    delete_on_termination = true
  }

  user_data = <<-EOF
              #!/bin/bash
              apt-get update -y
              apt-get install -y software-properties-common curl git python3 python3-pip
              # Install Ansible on controller
              add-apt-repository --yes --update ppa:ansible/ansible
              apt-get install -y ansible
              EOF

  tags = {
    Name = "${var.project_name}-controller"
    Role = "Controller-Ansible-Nagios"
  }
}

# Instance 2: Web Server (Nginx + HTML/CSS Website + NRPE)
resource "aws_instance" "web_server" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.web_instance_type
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.web_sg.id]
  key_name               = aws_key_pair.deployer.key_name

  root_block_device {
    volume_size           = 10
    volume_type           = "gp3"
    delete_on_termination = true
  }

  tags = {
    Name = "${var.project_name}-webserver"
    Role = "WebServer-Nginx"
  }
}

# -------------------------------------------------------------
# Dynamic Ansible Inventory Generation
# -------------------------------------------------------------
resource "local_file" "ansible_inventory" {
  content = templatefile("${path.module}/templates/inventory.tmpl", {
    controller_public_ip  = aws_instance.controller.public_ip
    controller_private_ip = aws_instance.controller.private_ip
    web_public_ip         = aws_instance.web_server.public_ip
    web_private_ip        = aws_instance.web_server.private_ip
    ssh_user              = "ubuntu"
    private_key_path      = var.private_key_path
  })
  filename = "${path.module}/../ansible/inventory.ini"
}
