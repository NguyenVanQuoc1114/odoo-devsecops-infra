output "controller_sg_id" {
  description = "ID của Security Group gắn cho Controller"
  value       = aws_security_group.controller.id
}

output "worker_sg_id" {
  description = "ID của Security Group gắn cho Worker (null nếu tắt worker SG)"
  value       = try(aws_security_group.worker[0].id, null)
}
