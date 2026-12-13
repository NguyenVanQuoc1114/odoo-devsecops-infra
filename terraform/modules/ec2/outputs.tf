output "controller_instance_id" {
  description = "Instance ID của EC2 Controller"
  value       = aws_instance.controller.id
}

output "controller_private_ip" {
  description = "Private IP của Controller trong Public Subnet"
  value       = aws_instance.controller.private_ip
}

output "controller_public_ip" {
  description = "Public IP của Controller"
  value       = aws_instance.controller.public_ip
}