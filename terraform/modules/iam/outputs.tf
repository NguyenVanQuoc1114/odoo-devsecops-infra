output "rke2_node_instance_profile_name" {
  description = "Tên IAM Instance Profile gắn cho các node RKE2 (Controller & Workers)"
  value       = aws_iam_instance_profile.rke2_node.name
}

output "rke2_node_role_arn" {
  description = "ARN của IAM Role cho các node RKE2"
  value       = aws_iam_role.rke2_node.arn
}
