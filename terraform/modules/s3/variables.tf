variable "project_name" {
  description = "Tên dự án dùng đặt prefix cho S3 bucket"
  type        = string
}

variable "force_destroy" {
  description = "Cho phép xóa S3 bucket ngay cả khi còn object (dùng cho môi trường lab/đồ án)"
  type        = bool
  default     = true
}

variable "backup_retention_days" {
  description = "Số ngày lưu trữ bản backup Velero trên S3 trước khi tự động xóa"
  type        = number
  default     = 30
}
