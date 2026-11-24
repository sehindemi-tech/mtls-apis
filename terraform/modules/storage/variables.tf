variable "ca_certificate_pem" {
  description = "The CA certificate in PEM format"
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
