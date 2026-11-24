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

variable "name_prefix" {
  description = "Prefix for every resource name in this module."
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9-]{1,20}$", var.name_prefix))
    error_message = "name_prefix must be 1 to 20 lowercase letters, digits or hyphens."
  }
}
