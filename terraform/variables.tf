variable "aws_region" {
  description = "AWS region cố định"
  type        = string
  default     = "ap-southeast-2"
}

variable "project_name" {
  description = "Tên dự án dùng để đặt tên và tag tài nguyên"
  type        = string
  default     = "odoo-devsecops-g14"
}

variable "vpc_cidr" {
  description = "CIDR chính cho VPC (chứa dải 10.0.14.0/24)"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR Public Subnet (chứa node Controller và CI/CD, kết nối IGW)"
  type        = string
  default     = "10.0.14.0/24"
}

variable "private_subnet_cidr" {
  description = "CIDR Private Subnet (2 node Worker dùng Squid qua Controller, không NAT GW)"
  type        = string
  default     = "10.0.114.0/24"
}

variable "availability_zone" {
  description = "Availability Zone trong ap-southeast-2"
  type        = string
  default     = "ap-southeast-2a"
}

variable "enable_default_sg" {
  description = "Quản lý Default Security Group cho VPC"
  type        = bool
  default     = true
}

variable "controller_ami_id" {
  description = "AMI ID của EC2 Controller (Ubuntu 24.04)"
  type        = string
}

variable "controller_instance_type" {
  description = "Instance type cho Controller và nhóm node"
  type        = string
}

variable "controller_key_name" {
  description = "Tên AWS EC2 Key Pair đã tạo sẵn trên console"
  type        = string
}

variable "controller_volume_size" {
  description = "Dung lượng root EBS volume cho Controller (GiB)"
  type        = number
}

variable "cicd_allowed_cidr" {
  description = "CIDR được phép truy cập Jenkins (8080), SonarQube (9000) và SSH vào CI/CD EC2"
  type        = string
  default     = "0.0.0.0/0"
}

variable "enable_cicd_instance" {
  description = "Bật/tắt tạo EC2 chạy Jenkins + SonarQube"
  type        = bool
  default     = true
}

variable "cicd_ami_id" {
  description = "AMI ID cho EC2 CI/CD (để trống sẽ dùng chung AMI của Controller)"
  type        = string
  default     = ""
}

variable "cicd_instance_type" {
  description = "Instance type cho EC2 CI/CD (khuyến nghị tối thiểu t3.large cho Jenkins + SonarQube)"
  type        = string
  default     = "t3.large"
}

variable "cicd_key_name" {
  description = "Tên Key Pair cho EC2 CI/CD (để trống sẽ dùng chung key của Controller)"
  type        = string
  default     = ""
}

variable "cicd_volume_size" {
  description = "Dung lượng root EBS volume cho EC2 CI/CD (GiB)"
  type        = number
  default     = 50
}

variable "ecr_repository_name" {
  description = "Tên AWS ECR repository cho Odoo image"
  type        = string
  default     = "odoo-app"
}

variable "ecr_max_image_count" {
  description = "Số lượng image tối đa giữ lại trong ECR"
  type        = number
  default     = 15
}

variable "ecr_force_delete" {
  description = "Cho phép xóa ECR repository ngay cả khi còn image"
  type        = bool
  default     = true
}