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

variable "enable_controller_eip" {
  description = "Gắn Elastic IP cố định cho EC2 Controller"
  type        = bool
  default     = true
}

variable "rke2_iam_instance_profile" {
  description = "Tên IAM Instance Profile gắn cho Controller và Workers (ECR + S3 Velero)"
  type        = string
  default     = null
}

variable "worker_count" {
  description = "Số lượng EC2 Worker trong Private Subnet"
  type        = number
  default     = 2
}

variable "private_subnet_id" {
  description = "Private Subnet ID nơi đặt các node Worker"
  type        = string
}

variable "worker_security_group_ids" {
  description = "Danh sách Security Group ID gắn cho các node Worker"
  type        = list(string)
  default     = []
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
  description = "Dung lượng EBS root volume cho mỗi Worker (GiB)"
  type        = number
  default     = 50
}