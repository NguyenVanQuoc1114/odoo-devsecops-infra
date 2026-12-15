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

output "worker_instance_ids" {
  description = "Danh sách Instance ID của các Worker"
  value       = aws_instance.worker[*].id
}

output "worker_private_ips" {
  description = "Danh sách Private IP của các Worker"
  value       = aws_instance.worker[*].private_ip
}

output "jenkins_instance_id" {
  description = "Instance ID của EC2 Jenkins"
  value       = try(aws_instance.jenkins[0].id, null)
}

output "jenkins_private_ip" {
  description = "Private IP của EC2 Jenkins"
  value       = try(aws_instance.jenkins[0].private_ip, null)
}

output "jenkins_public_ip" {
  description = "Public IP của EC2 Jenkins"
  value       = try(aws_instance.jenkins[0].public_ip, null)
}