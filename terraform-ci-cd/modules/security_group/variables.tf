variable "project_name" {
  description = "Tên dự án dùng đặt tên và tag"
  type        = string
}

variable "vpc_id" {
  description = "ID của VPC"
  type        = string
}

variable "allowed_cidr" {
  description = "CIDR được phép truy cập SSH (22), Jenkins (8080) và SonarQube (9000)"
  type        = string
  default     = "0.0.0.0/0"
}

variable "controller_sg_id" {
  description = "Security Group ID của Controller để mở port 6443 từ CI/CD EC2 (null nếu không mở)"
  type        = string
  default     = null
}
