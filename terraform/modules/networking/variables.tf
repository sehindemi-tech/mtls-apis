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
