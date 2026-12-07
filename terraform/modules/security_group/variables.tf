variable "project_name" {
  description = "Tên dự án dùng để đặt tên và tag"
  type        = string
}

variable "vpc_id" {
  description = "ID của VPC"
  type        = string
}

variable "public_ssh_cidr" {
  description = "CIDR được phép SSH (TCP 22) vào Controller; làm nhóm có thể để 0.0.0.0/0"
  type        = string
  default     = "0.0.0.0/0"
}

variable "enable_public_ssh" {
  description = "Bật/tắt rule SSH vào Controller"
  type        = bool
  default     = true
}