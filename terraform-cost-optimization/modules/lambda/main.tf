data "archive_file" "ec2_scheduler_zip" {
  type        = "zip"
  source_file = var.source_file
  output_path = "${path.module}/ec2_scheduler.zip"
}

resource "aws_lambda_function" "ec2_scheduler" {
  function_name    = "${var.project_name}-ec2-scheduler"
  role             = var.lambda_role_arn
  handler          = "handler.lambda_handler"
  runtime          = "python3.12"
  timeout          = 30
  filename         = data.archive_file.ec2_scheduler_zip.output_path
  source_code_hash = data.archive_file.ec2_scheduler_zip.output_base64sha256

  environment {
    variables = {
      SCHEDULE_TAG_KEY   = var.schedule_tag_key
      SCHEDULE_TAG_VALUE = var.schedule_tag_value
    }
  }

  tags = {
    Name = "${var.project_name}-ec2-scheduler"
  }
}
