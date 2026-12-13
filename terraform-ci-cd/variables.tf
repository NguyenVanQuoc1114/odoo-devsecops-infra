variable "aws_region" {
  description = "AWS region cố định"
  type        = string
  default     = "ap-southeast-2"
}

variable "project_name" {
  description = "Tên dự án (phải khớp với project_name của tầng core terraform/)"
  type        = string
  default     = "odoo-devsecops-g14"
}

variable "cicd_ami_id" {
  description = "AMI ID của EC2 CI/CD (Ubuntu 24.04)"
  type        = string
  default     = "ami-053ba1bd74519b67b"
}

variable "cicd_instance_type" {
  description = "Instance type cho EC2 CI/CD (m7i-flex.large: 2 vCPU, 8 GiB RAM, hỗ trợ Free Tier)"
  type        = string
  default     = "m7i-flex.large"
}

variable "cicd_key_name" {
  description = "Tên AWS EC2 Key Pair đã tạo sẵn trên console"
  type        = string
}

variable "cicd_volume_size" {
  description = "Dung lượng root EBS volume cho EC2 CI/CD (GiB)"
  type        = number
  default     = 50
}

variable "enable_cicd_eip" {
  description = "Gắn Elastic IP cố định cho EC2 CI/CD"
  type        = bool
  default     = true
}

variable "cicd_allowed_cidr" {
  description = "CIDR được phép truy cập SSH (22), Jenkins (8080) và SonarQube (9000)"
  type        = string
  default     = "0.0.0.0/0"
}

variable "ecr_repository_name" {
  description = "Tên AWS ECR repository cho ứng dụng Odoo"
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

variable "enable_controller_k8s_rule" {
  description = "Tự động thêm rule mở port 6443 trên Controller SG cho phép Jenkins deploy Helm"
  type        = bool
  default     = true
}
