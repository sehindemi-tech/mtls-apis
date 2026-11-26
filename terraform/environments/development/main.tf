module "networking" {
  source            = "../../modules/networking"
  name_prefix       = local.name_prefix
  vpc_settings      = var.vpc_settings
  private_zone_name = local.private_zone_name
}

module "security" {
  source                       = "../../modules/security"
  name_prefix                  = local.name_prefix
  kms_deletion_window_days     = local.kms_deletion_window_days
  log_group_names              = local.log_group_names
  ca_cert_settings             = local.ca_cert_settings
  client_cert_settings         = local.client_cert_settings
  server_cert_settings         = local.server_cert_settings
  allowed_client_subjects      = [local.client_subject]
  function_names               = local.function_names
  vpc_id                       = module.networking.vpc_id
  endpoint_security_group_id   = module.networking.endpoint_security_group_id
  dns_firewall_allowed_domains = local.dns_firewall_allowed_domains
  api_function_arn             = module.compute.api_lambda_function_arn
  deployment_group_arn         = local.deployment_group_arn
}

module "observability" {
  source                               = "../../modules/observability"
  name_prefix                          = local.name_prefix
  log_group_names                      = local.log_group_names
  log_retention_days                   = local.log_retention_days
  kms_key_arn                          = module.security.kms_key_arn
  vpc_id                               = module.networking.vpc_id
  flow_logs_role_arn                   = module.security.flow_logs_role_arn
  alb_arn                              = module.api.alb_arn
  alarm_email                          = local.alarm_email
  function_name                        = module.compute.api_lambda_function_name
  alb_5xx_alarm_threshold              = local.alb_5xx_alarm_threshold
  alb_arn_suffix                       = module.api.alb_arn_suffix
  tls_error_alarm_threshold            = local.tls_error_alarm_threshold
  server_certificate_arn               = module.security.acm_certificate_arn
  server_certificate_expiry_alarm_days = local.server_certificate_expiry_alarm_days
}

module "compute" {
  source = "../../modules/compute"
  # name_prefix                          = local.name_prefix
  api_lambda_settings                  = local.api_lambda_settings
  probe_lambda_settings                = local.probe_lambda_settings
  code_deploy_app_name                 = local.code_deploy_app_name
  code_deploy_pre_traffic_setting      = local.code_deploy_pre_traffic_setting
  codedeploy_deployment_group_settings = local.codedeploy_deployment_group_settings
}

module "storage" {
  source = "../../modules/storage"
  bucket = local.buckets
  # name_prefix        = local.name_prefix
  ca_certificate_pem = module.security.ca_certificate_pem
}

module "api" {
  source                = "../../modules/api"
  name_prefix           = local.name_prefix
  truststore_settings   = local.truststore_settings
  alb_settings          = local.alb_settings
  alb_lambda_permission = local.alb_lambda_permission
  alb_listener_settings = local.alb_listener_settings
  api_zone_settings     = local.api_zone_settings
}
