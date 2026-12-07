output "vpc_id" {
  description = "ID của VPC"
  value       = module.vpc.vpc_id
}

output "igw_id" {
  description = "ID của Internet Gateway"
  value       = module.vpc.igw_id
}

output "public_subnet_id" {
  description = "ID của Public Subnet (192.168.14.0/24)"
  value       = module.vpc.public_subnet_id
}

output "private_subnet_id" {
  description = "ID của Private Subnet (10.0.14.0/24)"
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