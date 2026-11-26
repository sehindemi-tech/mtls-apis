output "api_lambda_function_alias_name" {
  description = "The alias name of the API Lambda function."
  value       = aws_lambda_alias.api.name
}

output "api_lambda_function_alias_arn" {
  description = "The alias ARN of the Probe Lambda function."
  value       = aws_lambda_alias.api.arn
}

output "api_lambda_function_name" {
  description = "The name of the API Lambda function."
  value       = aws_lambda_function.api.function_name
}

output "api_lambda_function_arn" {
  description = "The ARN of the API Lambda function."
  value       = aws_lambda_function.api.arn
}

output "deployment_group_arn" {
  description = "The ARN of the CodeDeploy deployment group."
  value       = aws_codedeploy_deployment_group.api.arn
}
