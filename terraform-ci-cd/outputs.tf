output "cicd_instance_id" {
  description = "Instance ID của EC2 CI/CD (Jenkins + SonarQube)"
  value       = module.ec2.cicd_instance_id
}

output "cicd_private_ip" {
  description = "Private IP của EC2 CI/CD"
  value       = module.ec2.cicd_private_ip
}

output "cicd_public_ip" {
  description = "Public IP của EC2 CI/CD (truy cập Jenkins :8080, SonarQube :9000)"
  value       = module.ec2.cicd_public_ip
}

output "cicd_eip" {
  description = "Elastic IP của EC2 CI/CD"
  value       = module.ec2.cicd_eip
}

output "cicd_sg_id" {
  description = "Security Group ID của EC2 CI/CD"
  value       = module.security_group.cicd_sg_id
}

output "ecr_repository_url" {
  description = "URL của AWS ECR repository"
  value       = module.ecr.repository_url
}

output "ecr_repository_arn" {
  description = "ARN của AWS ECR repository"
  value       = module.ecr.repository_arn
}

output "cicd_instance_profile_name" {
  description = "Tên IAM Instance Profile gắn cho EC2 CI/CD"
  value       = module.iam.cicd_instance_profile_name
}
