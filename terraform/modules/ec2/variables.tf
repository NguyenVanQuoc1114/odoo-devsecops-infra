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
  description = "Instance type cho EC2 CI/CD (Jenkins + SonarQube)"
  type        = string
  default     = "t3.large"
}

variable "cicd_key_name" {
  description = "Tên Key Pair cho EC2 CI/CD (để trống sẽ dùng chung key của Controller)"
  type        = string
  default     = ""
}

variable "cicd_volume_size" {
  description = "Dung lượng EBS root volume cho EC2 CI/CD (GiB)"
  type        = number
  default     = 50
}

variable "cicd_security_group_ids" {
  description = "Danh sách Security Group ID gắn cho EC2 CI/CD"
  type        = list(string)
  default     = []
}

variable "cicd_iam_instance_profile" {
  description = "Tên IAM Instance Profile gắn cho EC2 CI/CD"
  type        = string
  default     = null
}