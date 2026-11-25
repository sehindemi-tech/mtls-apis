variable "vpc_id" {
  description = "ID of the VPC"
  type        = string
}

variable "flow_logs_role_arn" {
  description = "ARN of the IAM role for VPC flow logs"
  type        = string
}

variable "log_group_names" {
  description = "Log group names by role."
  type        = map(string)
}

variable "log_retention_days" {
  description = "Number of days to retain logs"
  type        = number
}

variable "kms_key_arn" {
  description = "ARN of the KMS key to use for encrypting log groups"
  type        = string
}

variable "name_prefix" {
  description = "Prefix for every resource name in this module."
  type        = string
}

variable "alb_arn" {
  description = "The ARN of the ALB."
  type        = string
}

variable "alarm_email" {
  description = "The email address to receive alarm notifications."
  type        = string
}

variable "function_name" {
  description = "Name of the Lambda function."
  type        = string
}

variable "alb_5xx_alarm_threshold" {
  description = "Threshold for ALB 5xx alarms."
  type        = number
}

variable "alb_arn_suffix" {
  description = "The ARN suffix of the ALB."
  type        = string
}

variable "tls_error_alarm_threshold" {
  description = "The threshold for TLS negotiation errors alarm."
  type        = number
}

variable "server_certificate_arn" {
  description = "ARN of the server certificate to monitor for expiry."
  type        = string
}

variable "server_certificate_expiry_alarm_days" {
  description = "Number of days before expiry to trigger the server certificate alarm."
  type        = number
}
