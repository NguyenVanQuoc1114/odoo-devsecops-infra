output "vpc_id" {
  value = aws_vpc.main.id
}

output "igw_id" {
  value = aws_internet_gateway.main.id
}

output "public_subnet_id" {
  value = aws_subnet.public.id
}

output "private_subnet_id" {
  value = aws_subnet.private.id
}

output "default_security_group_id" {
  value = try(aws_default_security_group.default[0].id, aws_vpc.main.default_security_group_id)
}