output "codedeploy_app_name" {
  value = module.compute.codedeploy_app_name
}

output "deployment_group_name" {
  value = module.compute.deployment_group_name
}

output "api_lambda_function_name" {
  value = module.compute.api_lambda_function_name
}

output "function_version" {
  value = module.compute.function_version
}

output "pre_traffic_function_name" {
  value = module.compute.pre_traffic_function_name
}

output "probe_function_name" {
  value = module.compute.probe_function_name
}
