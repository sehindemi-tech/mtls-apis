variable "account_id" {
  description = "The AWS account ID"
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.account_id))
    error_message = "account_id must be a 12 digit account ID."
  }
}


##Networking
variable "vpc_settings" {
  description = "Settings for the VPC"
  type = object({
    vpc_cidr                = string
    availability_zone_names = list(string)
    enable_dns_support      = bool
    enable_dns_hostnames    = bool
    private_netmask_length  = number
  })
}

variable "private_zone_name" {
  description = "The name of the private Route 53 hosted zone."
  type        = string
}


##Security
