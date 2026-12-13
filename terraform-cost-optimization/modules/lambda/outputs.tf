output "function_arn" {
  value = aws_lambda_function.ec2_scheduler.arn
}

output "function_name" {
  value = aws_lambda_function.ec2_scheduler.function_name
}
