resource "aws_secretsmanager_secret" "api_allowed_clients" {
  name                    = "${local.name_prefix}/api/allowed-clients"
  description             = "Runtime configuration for api allowed clients"
  kms_key_id              = aws_kms_key.this.arn
  recovery_window_in_days = 7
}

resource "aws_secretsmanager_secret_version" "config" {
  secret_id = aws_secretsmanager_secret.api_allowed_clients.id

  secret_string = jsonencode({
    allowed_client_subjects = var.allowed_client_subjects
  })
}



variable "allowed_client_subjects" {
  description = "Client certificate subjects the API function accepts."
  type        = list(string)
}

resource "aws_secretsmanager_secret" "client_credentials" {
  name                    = "${local.name_prefix}/mtls/client-credentials"
  description             = "Client certificate, private key and CA certificate for calling the API"
  kms_key_id              = aws_kms_key.this.arn
  recovery_window_in_days = 7
}

resource "aws_secretsmanager_secret_version" "client_credentials" {
  secret_id = aws_secretsmanager_secret.client_credentials.id

  secret_string = jsonencode({
    certificate_pem    = tls_locally_signed_cert.client.cert_pem
    private_key_pem    = tls_private_key.client.private_key_pem
    ca_certificate_pem = tls_self_signed_cert.ca.cert_pem
  })
}
