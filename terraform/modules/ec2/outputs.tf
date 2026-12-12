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

output "cicd_instance_id" {
  description = "Instance ID của EC2 CI/CD (Jenkins + SonarQube)"
  value       = try(aws_instance.cicd[0].id, null)
}

output "cicd_private_ip" {
  description = "Private IP của EC2 CI/CD"
  value       = try(aws_instance.cicd[0].private_ip, null)
}

output "cicd_public_ip" {
  description = "Public IP của EC2 CI/CD"
  value       = try(aws_instance.cicd[0].public_ip, null)
}