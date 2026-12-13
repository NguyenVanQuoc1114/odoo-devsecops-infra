output "cicd_sg_id" {
  description = "Security Group ID của EC2 CI/CD"
  value       = aws_security_group.cicd.id
}
