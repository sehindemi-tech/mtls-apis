output "kms_key_arn" {
  description = "ARN of the KMS key"
  value       = aws_kms_key.this.arn
}

output "flow_logs_role_arn" {
  description = "ARN of the IAM role for VPC flow logs"
  value       = aws_iam_role.flow_logs.arn
}

output "ca_certificate_pem" {
  description = "The CA certificate in PEM format"
  value       = tls_self_signed_cert.ca.cert_pem
}

output "api_role_arn" {
  description = "ARN of the IAM role for the API Lambda function"
  value       = aws_iam_role.api.arn
}

output "probe_role_arn" {
  description = "ARN of the IAM role for the probe Lambda function"
  value       = aws_iam_role.probe.arn
}

output "api_security_group_id" {
  description = "ID of the security group for the API Lambda function"
  value       = aws_security_group.lambda_api.id
}

output "api_alb_security_group_id" {
  description = "ID of the security group for the API ALB"
  value       = aws_security_group.alb.id
}

output "api_allowed_clients_secret_arn" {
  description = "ARN of the API allowed clients configuration secret"
  value       = aws_secretsmanager_secret.api_allowed_clients.arn
}

output "probe_security_group_id" {
  description = "ID of the security group for the probe Lambda function"
  value       = aws_security_group.lambda_probe.id
}

output "client_credentials_secret_arn" {
  description = "ARN of the client credentials secret"
  value       = aws_secretsmanager_secret.client_credentials.arn
}

output "acm_certificate_arn" {
  description = "The ARN of the ACM certificate for the API ALB."
  value       = aws_acm_certificate.server_cert.arn
}

output "pre_traffic_role_arn" {
  description = "ARN of the IAM role for the pre-traffic Lambda hook"
  value       = aws_iam_role.pre_traffic.arn
}

output "codedeploy_service_role_arn" {
  description = "ARN of the IAM role for CodeDeploy"
  value       = aws_iam_role.codedeploy.arn
}
