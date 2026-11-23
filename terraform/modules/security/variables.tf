variable "kms_deletion_window_days" {
  description = "Number of days before the KMS key is deleted"
  type        = number
}

variable "log_group_names" {
  description = "Log group names by role."
  type        = map(string)


}
