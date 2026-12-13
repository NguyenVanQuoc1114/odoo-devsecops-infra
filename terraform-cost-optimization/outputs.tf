output "lambda_function_name" {
  description = "Tên AWS Lambda function bật/tắt EC2"
  value       = module.lambda.function_name
}

output "lambda_function_arn" {
  description = "ARN của AWS Lambda function"
  value       = module.lambda.function_arn
}

output "start_schedule_arn" {
  description = "ARN của EventBridge Schedule bật EC2 (08:00)"
  value       = module.scheduler.start_schedule_arn
}

output "stop_schedule_arn" {
  description = "ARN của EventBridge Schedule tắt EC2 (00:00)"
  value       = module.scheduler.stop_schedule_arn
}
