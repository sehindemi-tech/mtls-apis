data "archive_file" "api" {
  type             = "zip"
  source_dir       = var.api_lambda_settings.source_dir
  output_path      = "${path.root}/.build/${var.api_lambda_settings.function_name}.zip"
  output_file_mode = "0644"
  excludes         = ["__pycache__", "*.pyc"]
}

resource "aws_lambda_function" "api" {
  function_name = var.api_lambda_settings.function_name
  description   = "Message backend API"
  role          = var.api_lambda_settings.api_role_arn

  runtime       = var.api_lambda_settings.runtime
  architectures = ["arm64"]
  handler       = "handler.lambda_handler"

  filename         = data.archive_file.api.output_path
  source_code_hash = data.archive_file.api.output_base64sha256

  memory_size = var.api_lambda_settings.memory_size
  timeout     = var.api_lambda_settings.timeout_seconds

  publish = true

  vpc_config {
    subnet_ids         = var.api_lambda_settings.vpc_config.subnet_ids
    security_group_ids = var.api_lambda_settings.vpc_config.security_group_ids
  }


  environment {
    variables = {
      CONFIG_SECRET_ARN = var.api_lambda_settings.environment.variables.CONFIG_SECRET_ARN
    }
  }

  logging_config {
    log_format            = "JSON"
    application_log_level = var.api_lambda_settings.logging_config.application_log_level
    system_log_level      = var.api_lambda_settings.logging_config.system_log_level
    log_group             = var.api_lambda_settings.logging_config.log_group
  }
}

resource "aws_lambda_alias" "api" {
  name             = "live"
  description      = "Live alias for the API Lambda function"
  function_name    = aws_lambda_function.api.function_name
  function_version = aws_lambda_function.api.version

  lifecycle {
    ignore_changes = [function_version, description, routing_config]
  }
}
