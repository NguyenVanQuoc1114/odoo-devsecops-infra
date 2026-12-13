variable "project_name" {
  description = "Tên dự án dùng đặt tên cho IAM role và policy"
  type        = string
}

variable "ecr_repository_arn" {
  description = "ARN của ECR repository để cấp quyền push/pull cho Jenkins"
  type        = string
}
