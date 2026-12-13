variable "aws_region" {
  description = "AWS region cố định"
  type        = string
  default     = "ap-southeast-2"
}

variable "project_name" {
  description = "Tên dự án dùng đặt tên và tag tài nguyên"
  type        = string
  default     = "odoo-devsecops-g14"
}

variable "schedule_tag_key" {
  description = "Tag key để lọc các EC2 cần bật/tắt tự động"
  type        = string
  default     = "Schedule"
}

variable "schedule_tag_value" {
  description = "Tag value để lọc các EC2 cần bật/tắt tự động"
  type        = string
  default     = "daily-08-00"
}

variable "timezone" {
  description = "Múi giờ cho EventBridge Scheduler"
  type        = string
  default     = "Asia/Ho_Chi_Minh"
}

variable "start_cron" {
  description = "Biểu thức cron bật EC2 (mặc định 08:00 hằng ngày)"
  type        = string
  default     = "cron(0 8 * * ? *)"
}

variable "stop_cron" {
  description = "Biểu thức cron tắt EC2 (mặc định 00:00 hằng ngày)"
  type        = string
  default     = "cron(0 0 * * ? *)"
}

variable "scheduler_state" {
  description = "Trạng thái của EventBridge Scheduler (ENABLED hoặc DISABLED)"
  type        = string
  default     = "ENABLED"
}
