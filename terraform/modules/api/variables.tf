variable "name_prefix" {
  description = "Prefix for every resource name in this module."
  type        = string
}

variable "truststore_settings" {
  description = "The truststore settings containing the CA certificate in PEM format."
  type = object({
    ca_certificate_pem                       = string
    ca_certificates_bundle_s3_bucket         = string
    ca_certificates_bundle_s3_key            = string
    ca_certificates_bundle_s3_object_version = string
  })
}
