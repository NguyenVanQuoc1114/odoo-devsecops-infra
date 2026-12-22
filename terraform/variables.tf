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
  description = "CIDR Private Subnet (chứa các Worker dùng Squid qua Controller, không NAT GW)"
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

variable "worker_volume_size" {
  description = "Dung lượng root EBS volume cho mỗi Worker (GiB)"
  type        = number
  default     = 100
}

variable "worker_count" {
  description = "Số lượng EC2 Worker triển khai trong Private Subnet"
  type        = number
  default     = 2
}

variable "enable_worker_sg" {
  description = "Bật/tắt Security Group chuyên dụng cho Worker (worker-sg)"
  type        = bool
  default     = true
}

variable "squid_proxy_port" {
  description = "Cổng Squid proxy trên Controller để Worker đi ra Internet"
  type        = number
  default     = 3128
}

variable "enable_squid_proxy_access" {
  description = "Bật/tắt rule cho phép Worker truy cập Squid proxy trên Controller"
  type        = bool
  default     = true
}

variable "worker_ingress_rules" {
  description = "Danh sách rule ingress bổ sung cho Worker SG (RKE2/etcd...)"
  type = list(object({
    description              = string
    from_port                = number
    to_port                  = number
    ip_protocol              = string
    cidr_ipv4                = optional(string)
    source_security_group_id = optional(string)
  }))
  default = []
}

variable "enable_jenkins" {
  description = "Bật/tắt tạo EC2 Jenkins và Jenkins Security Group trong Public Subnet"
  type        = bool
  default     = true
}

variable "jenkins_ami_id" {
  description = "AMI ID của EC2 Jenkins (để trống sẽ dùng chung controller_ami_id)"
  type        = string
  default     = ""
}

variable "jenkins_instance_type" {
  description = "Instance type cho EC2 Jenkins"
  type        = string
  default     = "m7i-flex.large"
}

variable "jenkins_key_name" {
  description = "Tên AWS EC2 Key Pair cho Jenkins (để trống sẽ dùng chung controller_key_name)"
  type        = string
  default     = "keypair-ci-cd-instance"
}

variable "jenkins_volume_size" {
  description = "Dung lượng root EBS volume cho EC2 Jenkins (GiB)"
  type        = number
  default     = 50
}

variable "jenkins_ssh_cidr" {
  description = "CIDR được phép SSH (TCP 22) vào EC2 Jenkins"
  type        = string
  default     = "0.0.0.0/0"
}

variable "jenkins_ui_cidr" {
  description = "CIDR được phép truy cập Jenkins Web UI"
  type        = string
  default     = "0.0.0.0/0"
}

variable "jenkins_ui_port" {
  description = "Cổng Jenkins Web UI (mặc định 8080)"
  type        = number
  default     = 8080
}

variable "sonarqube_ui_cidr" {
  description = "CIDR được phép truy cập SonarQube Web UI"
  type        = string
  default     = "0.0.0.0/0"
}

variable "sonarqube_ui_port" {
  description = "Cổng SonarQube Web UI (mặc định 9000)"
  type        = number
  default     = 9000
}