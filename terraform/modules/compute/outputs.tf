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

output "codedeploy_app_name" {
  description = "The name of the CodeDeploy application."
  value       = aws_codedeploy_app.api.name
}

output "deployment_group_name" {
  description = "The name of the CodeDeploy deployment group."
  value       = aws_codedeploy_deployment_group.api.deployment_group_name
}

output "function_version" {
  description = "The version of the API Lambda function."
  value       = aws_lambda_function.api.version
}

output "pre_traffic_function_name" {
  description = "The name of the pre-traffic Lambda function."
  value       = aws_lambda_function.pre_traffic.function_name
}

output "probe_function_name" {
  description = "The name of the probe Lambda function."
  value       = aws_lambda_function.probe.function_name
}
