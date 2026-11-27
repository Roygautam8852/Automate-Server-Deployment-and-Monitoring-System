output "vpc_id" {
  description = "The ID of the VPC created"
  value       = aws_vpc.main.id
}

output "controller_public_ip" {
  description = "Public IP address of the Controller Server"
  value       = aws_instance.controller.public_ip
}

output "controller_private_ip" {
  description = "Private IP address of the Controller Server"
  value       = aws_instance.controller.private_ip
}

output "webserver_public_ip" {
  description = "Public IP address of the Web Server"
  value       = aws_instance.web_server.public_ip
}

output "webserver_private_ip" {
  description = "Private IP address of the Web Server"
  value       = aws_instance.web_server.private_ip
}

output "ssh_controller_command" {
  description = "Command to SSH into Controller instance"
  value       = "ssh -i ${var.private_key_path} ubuntu@${aws_instance.controller.public_ip}"
}

output "ssh_webserver_command" {
  description = "Command to SSH into Web Server instance"
  value       = "ssh -i ${var.private_key_path} ubuntu@${aws_instance.web_server.public_ip}"
}

output "nagios_web_url" {
  description = "URL to access Nagios Core Web Interface"
  value       = "http://${aws_instance.controller.public_ip}/nagios"
}

output "website_url" {
  description = "URL to view deployed Nginx website"
  value       = "http://${aws_instance.web_server.public_ip}"
}
