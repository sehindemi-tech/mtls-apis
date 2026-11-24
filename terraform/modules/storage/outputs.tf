output "truststore_bucket" {
  description = "Bucket holding the CA bundle."
  value       = aws_s3_bucket.this["truststore"].id
}

output "ca_bundle_key" {
  description = "Object key of the CA bundle."
  value       = aws_s3_object.ca.key
}

output "ca_bundle_version_id" {
  description = "Object version of the CA bundle. The trust store pins it."
  value       = aws_s3_object.ca.version_id
}
