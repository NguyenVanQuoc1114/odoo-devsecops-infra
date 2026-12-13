variable "project_name" {
  description = "Tên dự án dùng đặt tên cho IAM role và policy"
  type        = string
}

variable "velero_bucket_arn" {
  description = "ARN của S3 Bucket dùng cho Velero backup"
  type        = string
}
