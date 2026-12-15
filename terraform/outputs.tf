output "vpc_id" {
  description = "ID của VPC"
  value       = module.vpc.vpc_id
}

output "igw_id" {
  description = "ID của Internet Gateway"
  value       = module.vpc.igw_id
}

output "public_subnet_id" {
  description = "ID của Public Subnet (10.0.14.0/24)"
  value       = module.vpc.public_subnet_id
}

output "private_subnet_id" {
  description = "ID của Private Subnet (10.0.114.0/24)"
  value       = module.vpc.private_subnet_id
}

output "default_security_group_id" {
  description = "ID của Default Security Group thuộc VPC"
  value       = module.vpc.default_security_group_id
}

output "public_route_table_id" {
  value = module.routetable.public_route_table_id
}

output "private_route_table_id" {
  value = module.routetable.private_route_table_id
}

output "controller_instance_id" {
  description = "Instance ID của EC2 Controller"
  value       = module.ec2.controller_instance_id
}

output "controller_private_ip" {
  description = "Private IP của EC2 Controller"
  value       = module.ec2.controller_private_ip
}

output "controller_public_ip" {
  description = "Public IP của EC2 Controller"
  value       = module.ec2.controller_public_ip
}

output "worker_instance_ids" {
  description = "Danh sách Instance ID của các Worker"
  value       = module.ec2.worker_instance_ids
}

output "worker_private_ips" {
  description = "Danh sách Private IP của các Worker"
  value       = module.ec2.worker_private_ips
}

output "worker_security_group_id" {
  description = "ID của Security Group gắn cho Worker"
  value       = module.security_group.worker_sg_id
}

output "jenkins_instance_id" {
  description = "Instance ID của EC2 Jenkins"
  value       = module.ec2.jenkins_instance_id
}

output "jenkins_private_ip" {
  description = "Private IP của EC2 Jenkins"
  value       = module.ec2.jenkins_private_ip
}

output "jenkins_public_ip" {
  description = "Public IP của EC2 Jenkins"
  value       = module.ec2.jenkins_public_ip
}

output "jenkins_security_group_id" {
  description = "ID của Security Group gắn cho Jenkins"
  value       = module.security_group.jenkins_sg_id
}

output "jenkins_url" {
  description = "URL truy cập Jenkins Web UI"
  value       = module.ec2.jenkins_public_ip != null ? "http://${module.ec2.jenkins_public_ip}:${var.jenkins_ui_port}" : null
}

output "sonarqube_url" {
  description = "URL truy cập SonarQube Web UI"
  value       = module.ec2.jenkins_public_ip != null ? "http://${module.ec2.jenkins_public_ip}:${var.sonarqube_ui_port}" : null
}