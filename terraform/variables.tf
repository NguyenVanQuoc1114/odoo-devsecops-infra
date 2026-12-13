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
  description = "CIDR Public Subnet (chứa node Controller, kết nối IGW)"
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

variable "enable_controller_eip" {
  description = "Gắn Elastic IP cố định cho EC2 Controller"
  type        = bool
  default     = true
}

variable "worker_count" {
  description = "Số lượng EC2 Worker trong Private Subnet"
  type        = number
  default     = 2
}

variable "worker_ami_id" {
  description = "AMI ID cho Workers (để trống sẽ dùng chung AMI của Controller)"
  type        = string
  default     = ""
}

variable "worker_instance_type" {
  description = "Instance type cho Workers (m7i-flex.large: 2 vCPU, 8 GiB RAM, hỗ trợ Free Tier)"
  type        = string
  default     = "m7i-flex.large"
}

variable "worker_key_name" {
  description = "Tên Key Pair cho Workers (để trống sẽ dùng chung key của Controller)"
  type        = string
  default     = ""
}

variable "worker_volume_size" {
  description = "Dung lượng root EBS volume cho mỗi Worker (GiB)"
  type        = number
  default     = 50
}

variable "velero_bucket_force_destroy" {
  description = "Cho phép xóa S3 bucket Velero ngay cả khi còn dữ liệu backup"
  type        = bool
  default     = true
}

variable "velero_backup_retention_days" {
  description = "Số ngày giữ bản backup Velero trên S3"
  type        = number
  default     = 30
}