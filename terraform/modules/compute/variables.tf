# variable "name_prefix" {
#   description = "Prefix for every resource name in this module."
#   type        = string
# }
variable "api_lambda_settings" {
  description = "Settings for the API Lambda function"
  type = object({
    function_name = string
    source_dir    = string
    api_role_arn  = string
    runtime       = string
    memory_size   = number

    timeout_seconds = number
    vpc_config = object({
      subnet_ids         = list(string)
      security_group_ids = list(string)
    })
    environment = object({
      variables = object({
        CONFIG_SECRET_ARN = string
      })
    })
    logging_config = object({
      log_format            = string
      application_log_level = string
      system_log_level      = string
      log_group             = string
    })
  })
}

variable "probe_lambda_settings" {
  description = "Settings for the probe Lambda function"
  type = object({

    function_name    = string
    probe_source_dir = string
    probe_role_arn   = string

    vpc_config = object({
      subnet_ids              = list(string)
      probe_security_group_id = string
    })

    environment = object({
      variables = object({
        API_HOST               = string
        CREDENTIALS_SECRET_ARN = string
      })
    })

    logging_config = object({
      application_log_level = string
      system_log_level      = string
      log_group             = string
    })

    runtime         = string
    memory_size     = number
    timeout_seconds = number
  })
}

variable "code_deploy_pre_traffic_setting" {
  description = "Settings for the CodeDeploy pre-traffic Lambda hook"
  type = object({
    pre_traffic_source_dir = string
    function_name          = string
    pre_traffic_role_arn   = string

    environment = object({
      variables = object({
        smoke_test_subject = string
      })
    })

    logging_config = object({
      application_log_level = string
      system_log_level      = string
      log_group             = string
    })
  })
}

variable "codedeploy_deployment_group_settings" {
  description = "The name of the CodeDeploy deployment group for the API"
  type = object({
    deployment_group_name  = string
    service_role_arn       = string
    deployment_config_name = string
    alarm_configuration = object({
      rollback_alarm_name = list(string)
    })
  })
}

variable "code_deploy_app_name" {
  description = "The name of the CodeDeploy application."
  type        = string
}
