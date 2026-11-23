output "kms_key_arn" {
  description = "ARN of the KMS key"
  value       = aws_kms_key.this.arn
}

output "flow_logs_role_arn" {
  description = "ARN of the IAM role for VPC flow logs"
  value       = aws_iam_role.flow_logs.arn
}
