output "hosted_zone_id" {
  description = "Route 53 Hosted Zone ID"
  value       = aws_route53_zone.main.zone_id
}

output "name_servers" {
  description = "4 bản ghi NS cần cấu hình tại nhà cung cấp tên miền (registrar)"
  value       = aws_route53_zone.main.name_servers
}

output "controller_public_ip" {
  description = "Public IP đang được trỏ bởi bản ghi A k8s.<domain_name>"
  value       = local.controller_ip
}

output "controller_eip" {
  description = "Elastic IP tĩnh của Controller (null nếu enable_controller_eip = false)"
  value       = var.enable_controller_eip ? aws_eip.controller[0].public_ip : null
}

output "k8s_a_record_fqdn" {
  description = "FQDN của bản ghi A cấp 3 (k8s.<domain_name>)"
  value       = aws_route53_record.k8s_a.fqdn
}

output "service_cname_fqdns" {
  description = "Bản đồ tên dịch vụ -> FQDN bản ghi CNAME cấp 4"
  value       = { for k, r in aws_route53_record.service_cnames : k => r.fqdn }
}
