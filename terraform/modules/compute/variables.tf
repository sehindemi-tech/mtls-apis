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
