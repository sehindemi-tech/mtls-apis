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
