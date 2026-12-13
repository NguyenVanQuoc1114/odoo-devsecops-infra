output "cicd_instance_profile_name" {
  description = "Tên IAM Instance Profile gắn cho EC2 CI/CD"
  value       = aws_iam_instance_profile.cicd.name
}

output "cicd_role_arn" {
  description = "ARN của IAM Role gắn cho EC2 CI/CD"
  value       = aws_iam_role.cicd.arn
}
