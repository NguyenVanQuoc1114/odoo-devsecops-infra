output "velero_bucket_name" {
  description = "Tên S3 Bucket dùng cho Velero backup"
  value       = aws_s3_bucket.velero.bucket
}

output "velero_bucket_arn" {
  description = "ARN của S3 Bucket dùng cho Velero backup"
  value       = aws_s3_bucket.velero.arn
}
