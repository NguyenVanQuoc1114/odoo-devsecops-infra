variable "project_name" {
  description = "Tên dự án dùng đặt prefix cho ECR repository"
  type        = string
}

variable "repository_name" {
  description = "Tên ECR repository cho ứng dụng Odoo"
  type        = string
  default     = "odoo-app"
}

variable "max_image_count" {
  description = "Số lượng image tối đa giữ lại trong ECR"
  type        = number
  default     = 15
}

variable "force_delete" {
  description = "Cho phép xóa repository ngay cả khi còn image"
  type        = bool
  default     = true
}
