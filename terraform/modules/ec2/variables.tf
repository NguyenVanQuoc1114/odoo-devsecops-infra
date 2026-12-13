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

variable "volume_size" {
  description = "Dung lượng EBS root volume (GiB)"
  type        = number
}