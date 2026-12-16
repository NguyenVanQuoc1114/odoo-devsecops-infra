variable "project_name" {
  description = "Tên dự án dùng để đặt tên và tag"
  type        = string
}

variable "vpc_id" {
  description = "ID của VPC"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR của VPC được phép truy cập các cổng metrics nội bộ"
  type        = string
}

variable "public_ssh_cidr" {
  description = "CIDR được phép SSH (TCP 22) vào Controller; làm nhóm có thể để 0.0.0.0/0"
  type        = string
  default     = "0.0.0.0/0"
}

variable "enable_public_ssh" {
  description = "Bật/tắt rule SSH vào Controller"
  type        = bool
  default     = true
}

variable "enable_worker_sg" {
  description = "Bật/tắt Security Group chuyên dụng cho Worker"
  type        = bool
  default     = true
}

variable "squid_proxy_port" {
  description = "Cổng Squid proxy trên Controller"
  type        = number
  default     = 3128
}

variable "enable_squid_proxy_access" {
  description = "Bật/tắt rule Worker -> Controller qua Squid proxy"
  type        = bool
  default     = true
}

variable "worker_ingress_rules" {
  description = "Rule ingress bổ sung cho Worker SG"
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

variable "enable_jenkins_sg" {
  description = "Bật/tắt Security Group chuyên dụng cho Jenkins"
  type        = bool
  default     = true
}

variable "jenkins_ssh_cidr" {
  description = "CIDR được phép SSH (TCP 22) vào Jenkins"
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