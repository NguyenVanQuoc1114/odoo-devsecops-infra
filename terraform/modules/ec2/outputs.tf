output "controller_instance_id" {
  description = "Instance ID của EC2 Controller"
  value       = aws_instance.controller.id
}

output "controller_private_ip" {
  description = "Private IP của Controller trong Public Subnet"
  value       = aws_instance.controller.private_ip
}

output "controller_public_ip" {
  description = "Public IP của Controller (Elastic IP nếu enable_controller_eip = true)"
  value       = coalesce(try(aws_eip.controller[0].public_ip, null), aws_instance.controller.public_ip)
}

output "controller_eip" {
  description = "Elastic IP của Controller"
  value       = try(aws_eip.controller[0].public_ip, null)
}

output "worker_instance_ids" {
  description = "Danh sách Instance ID của các EC2 Worker"
  value       = aws_instance.workers[*].id
}

output "worker_private_ips" {
  description = "Danh sách Private IP của các EC2 Worker"
  value       = aws_instance.workers[*].private_ip
}