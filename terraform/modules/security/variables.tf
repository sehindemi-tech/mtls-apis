variable "kms_deletion_window_days" {
  description = "Number of days before the KMS key is deleted"
  type        = number
}

variable "log_group_names" {
  description = "Log group names by role."
  type        = map(string)
}

variable "server_cert_settings" {
  type = object({
    server_common_name  = string
    server_dns_names    = list(string)
    validity_hours      = number
    early_renewal_hours = number
  })
}

variable "ca_cert_settings" {
  type = object({
    validity_hours      = number
    early_renewal_hours = number
  })
}

variable "client_cert_settings" {
  type = object({
    validity_hours      = number
    early_renewal_hours = number
    client_common_name  = string
  })
}

variable "function_names" {
  description = "Mapping of function names"
  type        = map(string)
}


variable "vpc_id" {
  description = "The ID of the VPC"
  type        = string
}

variable "endpoint_security_group_id" {
  description = "The ID of the endpoint security group"
  type        = string
}


variable "dns_firewall_allowed_domains" {
  description = "List of allowed DNS domains for the firewall"
  type        = list(string)
}

variable "name_prefix" {
  description = "The name prefix for resources"
  type        = string
}

variable "api_function_arn" {
  description = "ARN of the API Lambda function"
  type        = string
}

# variable "deployment_group_arn" {
#   description = "ARN of the CodeDeploy deployment group"
#   type        = string
# }
