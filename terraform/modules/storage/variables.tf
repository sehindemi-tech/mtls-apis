variable "ca_certificate_pem" {
  description = "The CA certificate in PEM format"
  type        = string
}

# variable "name_prefix" {
#   description = "Prefix for every resource name in this module."
#   type        = string
# }

variable "bucket" {
  description = "The S3 bucket configurations."
  type = map(object({
    name                               = string
    versioned                          = bool
    expiration_days                    = number
    noncurrent_version_expiration_days = number
    force_destroy                      = bool
  }))
}
