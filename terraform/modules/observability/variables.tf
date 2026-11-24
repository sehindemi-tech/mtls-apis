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
  validation {
    condition     = can(regex("^[a-z0-9-]{1,20}$", var.name_prefix))
    error_message = "name_prefix must be 1 to 20 lowercase letters, digits or hyphens."
  }
}
