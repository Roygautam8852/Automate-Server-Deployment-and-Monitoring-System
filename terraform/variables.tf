variable "aws_region" {
  description = "The AWS region to deploy infrastructure"
  type        = string
  default     = "ap-southeast-2"
}

variable "project_name" {
  description = "Project name tag prefix"
  type        = string
  default     = "int333-auto-deploy-monitor"
}

variable "environment" {
  description = "Environment identifier"
  type        = string
  default     = "dev"
}

variable "key_name" {
  description = "Name of the AWS EC2 Key Pair for SSH access"
  type        = string
  default     = "devops-keypair"
}

variable "public_key_path" {
  description = "Local path to the SSH public key file to upload to AWS"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

variable "private_key_path" {
  description = "Local path to the SSH private key file for Ansible SSH connection"
  type        = string
  default     = "~/.ssh/id_rsa"
}

variable "controller_instance_type" {
  description = "EC2 instance type for Controller (Ansible + Nagios)"
  type        = string
  default     = "t3.small" # 2 vCPU, 2 GB RAM (or t2.medium)
}

variable "web_instance_type" {
  description = "EC2 instance type for Web Server (Nginx + Website)"
  type        = string
  default     = "t3.micro" # AWS Free Tier eligible in ap-southeast-2
}

variable "admin_ip_cidr" {
  description = "Admin IP CIDR for SSH and Nagios Web UI access (e.g. 0.0.0.0/0 for unrestricted or specific IP/32)"
  type        = string
  default     = "0.0.0.0/0"
}
