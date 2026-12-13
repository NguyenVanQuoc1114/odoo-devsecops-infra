variable "project_name" {
  description = "Tên dự án dùng đặt tên và tag"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID nơi đặt EC2 CI/CD (Public Subnet)"
  type        = string
}

variable "security_group_ids" {
  description = "Danh sách Security Group ID gắn cho EC2 CI/CD"
  type        = list(string)
}

variable "iam_instance_profile" {
  description = "Tên IAM Instance Profile gắn cho EC2 CI/CD"
  type        = string
}

variable "ami_id" {
  description = "AMI ID cho EC2 CI/CD"
  type        = string
}

variable "instance_type" {
  description = "Instance type cho EC2 CI/CD"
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

variable "enable_eip" {
  description = "Gắn Elastic IP cố định cho EC2 CI/CD"
  type        = bool
  default     = true
}
