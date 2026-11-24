data "archive_file" "probe" {
  type             = "zip"
  source_dir       = var.probe_lambda_settings.probe_source_dir
  output_path      = "${path.root}/.build/${var.probe_lambda_settings.probe_source_dir}.zip"
  output_file_mode = "0644"
  excludes         = ["__pycache__", "*.pyc"]
}

resource "aws_lambda_function" "probe" {
  function_name = var.probe_lambda_settings.function_name
  description   = "Smoke test for the mTLS API run from inside the VPC"
  role          = var.probe_lambda_settings.probe_role_arn

  runtime       = var.probe_lambda_settings.runtime
  architectures = ["arm64"]
  handler       = "handler.lambda_handler"

  filename         = data.archive_file.probe.output_path
  source_code_hash = data.archive_file.probe.output_base64sha256

  memory_size = var.probe_lambda_settings.memory_size
  timeout     = var.probe_lambda_settings.timeout_seconds

  vpc_config {
    subnet_ids         = var.probe_lambda_settings.vpc_config.subnet_ids
    security_group_ids = [var.probe_lambda_settings.vpc_config.probe_security_group_id]
  }

  environment {
    variables = {
      API_HOST               = var.probe_lambda_settings.environment.variables.API_HOST
      CREDENTIALS_SECRET_ARN = var.probe_lambda_settings.environment.variables.CREDENTIALS_SECRET_ARN
    }
  }

  logging_config {
    log_format            = "JSON"
    application_log_level = var.probe_lambda_settings.logging_config.application_log_level
    system_log_level      = var.probe_lambda_settings.logging_config.system_log_level
    log_group             = var.probe_lambda_settings.logging_config.log_group
  }
}
