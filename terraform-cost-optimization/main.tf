module "iam" {
  source = "./modules/iam"

  project_name = var.project_name
}

module "lambda" {
  source = "./modules/lambda"

  project_name       = var.project_name
  lambda_role_arn    = module.iam.lambda_role_arn
  source_file        = "${path.module}/lambda_src/handler.py"
  schedule_tag_key   = var.schedule_tag_key
  schedule_tag_value = var.schedule_tag_value
}

module "scheduler" {
  source = "./modules/scheduler"

  project_name        = var.project_name
  timezone            = var.timezone
  start_cron          = var.start_cron
  stop_cron           = var.stop_cron
  scheduler_state     = var.scheduler_state
  lambda_function_arn = module.lambda.function_arn
}
