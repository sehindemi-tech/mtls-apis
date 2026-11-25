resource "aws_lb_trust_store" "ca" {
  name                             = "${var.name_prefix}-${substr(sha256(var.truststore_settings.ca_certificate_pem), 0, 8)}"
  ca_certificates_bundle_s3_bucket = var.truststore_settings.ca_certificates_bundle_s3_bucket
  ca_certificates_bundle_s3_key    = var.truststore_settings.ca_certificates_bundle_s3_key

  ca_certificates_bundle_s3_object_version = var.truststore_settings.ca_certificates_bundle_s3_object_version

  lifecycle {
    create_before_destroy = true
  }
}
