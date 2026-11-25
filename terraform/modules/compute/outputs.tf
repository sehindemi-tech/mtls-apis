output "api_lambda_function_alias_name" {
  description = "The alias name of the API Lambda function."
  value       = aws_lambda_alias.api.name
}
