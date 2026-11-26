resource "aws_codedeploy_app" "api" {
  name             = "${var.name_prefix}-codedeploy"
  compute_platform = "Lambda"
}

data "archive_file" "pre_traffic" {
  type             = "zip"
  source_dir       = var.code_deploy_pre_traffic_setting.pre_traffic_source_dir
  output_path      = "${path.root}/.build/${var.code_deploy_pre_traffic_setting.function_name}.zip"
  output_file_mode = "0644"
  excludes         = ["__pycache__", "*.pyc"]
}

resource "aws_lambda_function" "pre_traffic" {
  function_name = var.code_deploy_pre_traffic_setting.function_name
  description   = "CodeDeploy BeforeAllowTraffic hook, this will be used to test traffic and deployment before it is allowed"
  role          = var.code_deploy_pre_traffic_setting.pre_traffic_role_arn

  runtime       = "python3.13"
  architectures = ["arm64"]
  handler       = "pre_traffic.lambda_handler"

  filename         = data.archive_file.pre_traffic.output_path
  source_code_hash = data.archive_file.pre_traffic.output_base64sha256

  memory_size = 128
  timeout     = 60

  environment {
    variables = {
      SMOKE_TEST_SUBJECT = var.code_deploy_pre_traffic_setting.environment.variables.smoke_test_subject
    }
  }

  logging_config {
    log_format            = "JSON"
    application_log_level = var.code_deploy_pre_traffic_setting.logging_config.application_log_level
    system_log_level      = var.code_deploy_pre_traffic_setting.logging_config.system_log_level
    log_group             = var.code_deploy_pre_traffic_setting.logging_config.log_group
  }
}
