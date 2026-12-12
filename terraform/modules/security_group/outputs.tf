output "controller_sg_id" {
  description = "ID của Security Group gắn cho Controller"
  value       = aws_security_group.controller.id
}

output "cicd_sg_id" {
  description = "ID của Security Group gắn cho CI/CD EC2 (Jenkins + SonarQube)"
  value       = aws_security_group.cicd.id
}