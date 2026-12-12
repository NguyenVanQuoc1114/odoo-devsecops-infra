output "repository_url" {
  description = "URL của AWS ECR repository (dùng để docker push/pull)"
  value       = aws_ecr_repository.app.repository_url
}

output "repository_arn" {
  description = "ARN của AWS ECR repository"
  value       = aws_ecr_repository.app.arn
}

output "repository_name" {
  description = "Tên đầy đủ của AWS ECR repository"
  value       = aws_ecr_repository.app.name
}
