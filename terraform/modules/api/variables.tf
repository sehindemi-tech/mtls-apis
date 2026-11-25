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

variable "alb_settings" {
  description = "The settings for the API ALB."
  type = object({
    alb_security_group_id      = string
    subnet_ids                 = list(string)
    enable_deletion_protection = bool
  })
}

variable "alb_lambda_permission" {
  description = "The settings for the ALB Lambda permission."
  type = object({
    function_name       = string
    function_alias_name = string
    function_alias_arn  = string
  })
}

variable "alb_listener_settings" {
  description = "The settings for the ALB listener."
  type = object({
    alb_ssl_policy         = string
    server_certificate_arn = string
  })
}

variable "api_zone_settings" {
  description = "The settings for the API Route 53 zone."
  type = object({
    private_zone_id = string
    api_fqdn        = string
  })
}
