variable "ca_certificate_pem" {
  description = "The CA certificate in PEM format"
  type        = string
}

variable "name_prefix" {
  description = "Prefix for every resource name in this module."
  type        = string
}
