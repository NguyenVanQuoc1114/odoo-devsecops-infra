variable "aws_region" {
  description = "AWS region chứa EC2 Controller"
  type        = string
  default     = "ap-southeast-2"
}

variable "project_name" {
  description = "Tên dự án dùng để gắn tag tài nguyên"
  type        = string
  default     = "odoo-devsecops-g14"
}

variable "domain_name" {
  description = "Tên miền cho Route 53 Public Hosted Zone (ví dụ: nt548.group14.shop)"
  type        = string
}

variable "k8s_subdomain" {
  description = "Subdomain cho bản ghi A trỏ về EC2 Controller (mặc định: main -> main.<domain_name>)"
  type        = string
  default     = "main"
}

variable "controller_tag_name" {
  description = "Giá trị tag Name của EC2 Controller để tự động lookup"
  type        = string
  default     = "odoo-devsecops-g14-controller"
}

variable "controller_public_ip" {
  description = "Override thủ công Public IP của EC2 Controller (để trống để tự động lookup từ EC2 đang chạy hoặc EIP)"
  type        = string
  default     = ""
}

variable "enable_controller_eip" {
  description = "Cấp phát và gắn Elastic IP tĩnh cho EC2 Controller (tránh đổi IP khi Stop/Start)"
  type        = bool
  default     = false
}

variable "cname_subdomains" {
  description = "Danh sách các subdomain CNAME (<service>.<domain_name>) trỏ về main.<domain_name>"
  type        = list(string)
  default = [
    "odoo",
    "argocd",
    "grafana",
    "prometheus",
    "alertmanager",
    "jenkins",
  ]
}

variable "record_ttl" {
  description = "TTL (giây) cho các bản ghi DNS"
  type        = number
  default     = 300
}
