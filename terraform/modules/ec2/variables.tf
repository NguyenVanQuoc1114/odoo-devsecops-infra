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

variable "enable_jenkins" {
  description = "Bật/tắt tạo EC2 Jenkins"
  type        = bool
  default     = false
}

variable "jenkins_subnet_id" {
  description = "Subnet ID nơi đặt EC2 Jenkins (Public Subnet)"
  type        = string
  default     = ""
}

variable "jenkins_security_group_ids" {
  description = "Danh sách Security Group ID gắn cho EC2 Jenkins"
  type        = list(string)
  default     = []
}

variable "jenkins_ami_id" {
  description = "AMI ID cho EC2 Jenkins (để trống sẽ dùng chung ami_id của Controller)"
  type        = string
  default     = ""
}

variable "jenkins_instance_type" {
  description = "Instance type cho EC2 Jenkins"
  type        = string
  default     = "m7i-flex.large"
}

variable "jenkins_key_name" {
  description = "Tên Key Pair cho EC2 Jenkins (để trống sẽ dùng chung key_name của Controller)"
  type        = string
  default     = "keypair-ci-cd-instance"
}

variable "jenkins_volume_size" {
  description = "Dung lượng EBS root volume cho EC2 Jenkins (GiB)"
  type        = number
  default     = 50
}