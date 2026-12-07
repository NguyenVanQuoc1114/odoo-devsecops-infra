variable "project_name" {
  description = "Tên dự án dùng để đặt tag"
  type        = string
}

variable "vpc_id" {
  description = "ID của VPC"
  type        = string
}

variable "igw_id" {
  description = "ID của Internet Gateway cho Public Route Table"
  type        = string
}

variable "public_subnet_id" {
  description = "ID của Public Subnet (chứa node Controller)"
  type        = string
}

variable "private_subnet_id" {
  description = "ID của Private Subnet (chứa 2 node Worker dùng Squid)"
  type        = string
}