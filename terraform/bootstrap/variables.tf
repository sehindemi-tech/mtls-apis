variable "account_id" {
  description = "The AWS account ID"
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.account_id))
    error_message = "account_id must be a 12 digit account ID."
  }
}

variable "state_s3_kms_key" {
  description = "The settings for the state S3 KMS key"
  type = object({
    description             = string
    deletion_window_in_days = number
    enable_key_rotation     = bool
  })
}

variable "s3_bucket_settings" {
  description = "The S3 bucket settings for the project"
  type = map(object({
    name          = string
    force_destroy = optional(bool, false)
    description   = optional(string)
    versioning    = optional(bool, true)
    sse_algorithm = optional(string, "aws:kms")
  }))
}
