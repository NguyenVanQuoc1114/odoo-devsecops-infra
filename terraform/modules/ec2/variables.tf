variable "project_name" {
  description = "Tên dự án dùng đặt tên và tag"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID nơi đặt Controller (Public Subnet)"
  type        = string
}

variable "security_group_ids" {
  description = "Danh sách Security Group ID gắn cho Controller"
  type        = list(string)
  default     = []
}

variable "ami_id" {
  description = "AMI ID cho Controller"
  type        = string
}

variable "instance_type" {
  description = "Instance type cho Controller"
  type        = string
}

variable "key_name" {
  description = "Tên Key Pair EC2"
  type        = string
}

variable "controller_volume_size" {
  description = "Dung lượng EBS root volume cho Controller (GiB)"
  type        = number
}

variable "worker_volume_size" {
  description = "Dung lượng EBS root volume cho mỗi Worker (GiB)"
  type        = number
}

variable "worker_count" {
  description = "Số lượng EC2 Worker cần tạo"
  type        = number
  default     = 0
}

variable "worker_subnet_id" {
  description = "Subnet ID nơi đặt các Worker (Private Subnet)"
  type        = string
  default     = ""
}

variable "worker_security_group_ids" {
  description = "Danh sách Security Group ID gắn cho Worker"
  type        = list(string)
  default     = []
}
