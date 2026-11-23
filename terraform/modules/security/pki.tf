resource "tls_private_key" "ca" {
  algorithm = "RSA"
  rsa_bits  = 4096
}


resource "tls_self_signed_cert" "ca" {
  private_key_pem = tls_private_key.ca.private_key_pem

  subject {
    common_name  = "${local.name_prefix} private CA"
    organization = local.org
  }

  is_ca_certificate     = true
  max_path_length       = 0
  validity_period_hours = var.ca_cert_settings.validity_hours
  early_renewal_hours   = var.ca_cert_settings.early_renewal_hours
  set_subject_key_id    = true
  set_authority_key_id  = true

  allowed_uses = [
    "cert_signing",
    "crl_signing",
  ]
}

### Server Key
resource "tls_private_key" "server" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "tls_cert_request" "server" {
  private_key_pem = tls_private_key.server.private_key_pem
  dns_names       = var.server_cert_settings.server_dns_names

  subject {
    common_name  = var.server_cert_settings.server_common_name
    organization = local.org
  }
}

resource "tls_locally_signed_cert" "server" {
  cert_request_pem   = tls_cert_request.server.cert_request_pem
  ca_private_key_pem = tls_private_key.ca.private_key_pem
  ca_cert_pem        = tls_self_signed_cert.ca.cert_pem

  validity_period_hours = var.server_cert_settings.validity_hours
  early_renewal_hours   = var.server_cert_settings.early_renewal_hours
  set_subject_key_id    = true

  allowed_uses = [
    "digital_signature",
    "key_encipherment",
    "server_auth",
  ]

  lifecycle {
    precondition {
      condition     = var.server_cert_settings.validity_hours > var.server_cert_settings.early_renewal_hours
      error_message = "server_cert_settings.validity_hours must exceed server_cert_settings.early_renewal_hours, otherwise the certificate is reissued on every apply."
    }
  }
}


#### Client Key
resource "tls_private_key" "client" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "tls_cert_request" "client" {
  private_key_pem = tls_private_key.client.private_key_pem

  subject {
    common_name  = var.client_cert_settings.client_common_name
    organization = local.org
  }
}

resource "tls_locally_signed_cert" "client" {
  cert_request_pem   = tls_cert_request.client.cert_request_pem
  ca_private_key_pem = tls_private_key.ca.private_key_pem
  ca_cert_pem        = tls_self_signed_cert.ca.cert_pem

  validity_period_hours = var.client_cert_settings.validity_hours
  early_renewal_hours   = var.client_cert_settings.early_renewal_hours
  set_subject_key_id    = true

  allowed_uses = [
    "digital_signature",
    "client_auth",
  ]

  lifecycle {
    precondition {
      condition     = var.client_cert_settings.validity_hours > var.client_cert_settings.early_renewal_hours
      error_message = "client_cert_settings.validity_hours must exceed client_cert_settings.early_renewal_hours otherwise the certificate is reissued on every apply."
    }
  }
}

resource "aws_acm_certificate" "server_cert" {
  private_key       = tls_private_key.server.private_key_pem
  certificate_body  = tls_locally_signed_cert.server.cert_pem
  certificate_chain = tls_self_signed_cert.ca.cert_pem

  tags = {
    Name = "${local.name_prefix}-acm-server"
  }

  lifecycle {
    create_before_destroy = true
  }
}
