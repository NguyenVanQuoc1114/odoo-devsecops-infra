output "cicd_instance_id" {
  description = "Instance ID của EC2 CI/CD"
  value       = aws_instance.cicd.id
}

output "cicd_private_ip" {
  description = "Private IP của EC2 CI/CD"
  value       = aws_instance.cicd.private_ip
}

output "cicd_public_ip" {
  description = "Public IP của EC2 CI/CD (Elastic IP nếu enable_eip = true)"
  value       = coalesce(try(aws_eip.cicd[0].public_ip, null), aws_instance.cicd.public_ip)
}

output "cicd_eip" {
  description = "Elastic IP của EC2 CI/CD"
  value       = try(aws_eip.cicd[0].public_ip, null)
}
