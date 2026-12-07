output "controller_sg_id" {
  description = "ID của Security Group gắn cho Controller"
  value       = aws_security_group.controller.id
}