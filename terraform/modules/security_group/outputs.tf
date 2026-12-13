output "controller_sg_id" {
  description = "ID của Security Group gắn cho Controller"
  value       = aws_security_group.controller.id
}

output "worker_sg_id" {
  description = "ID của Security Group gắn cho các node Worker"
  value       = aws_security_group.worker.id
}