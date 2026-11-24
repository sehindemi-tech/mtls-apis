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
}
