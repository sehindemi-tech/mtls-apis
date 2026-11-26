locals {
  # org         = "sehindemi-tech"
  organization = "sehindemi-tech"
  workload     = "mtls-private-api"
  project      = "mtls-private-api"
  environment  = "dev"
  region       = "eu-west-2"
  partition    = "aws"
  name_prefix  = "${local.workload}-${local.environment}"
  account_id   = data.aws_caller_identity.current.account_id
}

locals {
  tags = {
    Environment = local.environment
    Project     = local.project
    Workload    = local.workload
    Owner       = "Sehindemi"
    Region      = local.region
    ManagedBy   = "terraform"
  }
}

##Networking
locals {
  private_zone_name = "${local.environment}.sehindemi-tech.internal"
  api_dns_name      = "api.${local.private_zone_name}"
}

##Security
locals {
  kms_deletion_window_days     = 7
  client_subject               = "CN=${local.client_cert_settings.client_common_name},O=${local.organization}"
  dns_firewall_allowed_domains = ["amazonaws.com.", "*.amazonaws.com.", "${local.private_zone_name}.", "*.${local.private_zone_name}."]
}

#pki settings
locals {
  ca_cert_settings = {
    validity_hours      = 26280 # 3 years validity
    early_renewal_hours = 3360  # 140 days early renewal
  }

  client_cert_settings = {
    validity_hours      = 2160 # 90 days validity
    early_renewal_hours = 336  # 14 days early renewal
    client_common_name  = "client-test-server"
  }

  server_cert_settings = {
    validity_hours      = 2160 # 90 days validity
    early_renewal_hours = 336  # 14 days early renewal
    server_common_name  = local.api_dns_name
    server_dns_names    = [local.api_dns_name]
  }
}

locals {
  function_names = {
    api         = "${local.name_prefix}-api"
    probe       = "${local.name_prefix}-probe"
    pre_traffic = "CodeDeployHook_${local.name_prefix}-pre-traffic"
  }
  log_group_names = merge(
    { for role, name in local.function_names : role => "/aws/lambda/${name}" },
    {
      flow           = "/${local.name_prefix}/vpc-flow-logs"
      dns            = "/${local.name_prefix}/resolver-query-logs"
      alb_access     = "/${local.name_prefix}/alb-access-logs"
      alb_connection = "/${local.name_prefix}/alb-connection-logs"
    }
  )
}

#### Observability Module
locals {
  log_retention_days                   = 7
  alarm_email                          = "sehindemitech@gmail.com"
  alb_5xx_alarm_threshold              = 5
  tls_error_alarm_threshold            = 5
  server_certificate_expiry_alarm_days = 30
}


### Storage Module
locals {
  buckets = {
    truststore = {
      name                               = "${local.name_prefix}-truststore-${local.account_id}"
      versioned                          = true
      expiration_days                    = null
      noncurrent_version_expiration_days = null
      force_destroy                      = true ## Will be false in prod
    }
  }
}



##Compute Module
locals {
  api_lambda_settings = {
    source_dir      = "${path.module}/../../../functions/api"
    function_name   = local.function_names["api"]
    api_role_arn    = module.security.api_role_arn
    runtime         = "python3.13"
    memory_size     = 128
    timeout_seconds = 10
    vpc_config = {
      subnet_ids         = module.networking.private_subnet_ids
      security_group_ids = [module.security.api_security_group_id]
    }
    environment = {
      variables = {
        CONFIG_SECRET_ARN = module.security.api_allowed_clients_secret_arn
      }
    }
    logging_config = {
      log_format            = "JSON"
      application_log_level = "INFO"
      system_log_level      = "INFO"
      log_group             = local.log_group_names["api"]
    }
  }

  probe_lambda_settings = {
    probe_source_dir = "${path.module}/../../../functions/probe"
    function_name    = local.function_names["probe"]
    probe_role_arn   = module.security.probe_role_arn
    runtime          = "python3.13"
    memory_size      = 128
    timeout_seconds  = 10

    vpc_config = {
      subnet_ids              = module.networking.private_subnet_ids
      probe_security_group_id = module.security.probe_security_group_id
    }

    environment = {
      variables = {
        API_HOST               = local.api_dns_name
        CREDENTIALS_SECRET_ARN = module.security.client_credentials_secret_arn
      }
    }

    logging_config = {
      application_log_level = "INFO"
      system_log_level      = "INFO"
      log_group             = local.log_group_names["probe"]
    }
  }

  code_deploy_pre_traffic_setting = {
    pre_traffic_source_dir = "${path.module}/../../../functions/pre_traffic"
    function_name          = local.function_names["pre_traffic"]
    pre_traffic_role_arn   = module.security.pre_traffic_role_arn

    environment = {
      variables = {
        smoke_test_subject = "CN=${local.client_cert_settings.client_common_name},O=${local.organization}"
      }
    }

    logging_config = {
      application_log_level = "INFO"
      system_log_level      = "INFO"
      log_group             = local.log_group_names["pre_traffic"]
    }
  }
}

locals {
  code_deploy_app_name  = "${local.name_prefix}-codedeploy"
  deployment_group_name = "${local.name_prefix}-deployment-group"

  deployment_group_arn = "arn:${local.partition}:codedeploy:${local.region}:${local.account_id}:deploymentgroup:${local.code_deploy_app_name}/${local.deployment_group_name}"
}

locals {
  codedeploy_deployment_group_settings = {
    deployment_group_name  = local.deployment_group_name
    service_role_arn       = module.security.codedeploy_service_role_arn
    deployment_config_name = "CodeDeployDefault.LambdaCanary10Percent5Minutes"
    alarm_configuration = {
      rollback_alarm_name = module.observability.rollback_alarm_names
    }
  }
}

### API/ ALB Module

# Truststore settings for the API module
locals {
  truststore_settings = {
    ca_certificate_pem                       = module.security.ca_certificate_pem
    ca_certificates_bundle_s3_bucket         = module.storage.truststore_bucket
    ca_certificates_bundle_s3_key            = module.storage.ca_bundle_key
    ca_certificates_bundle_s3_object_version = module.storage.ca_bundle_version_id
  }
}

## ALB settings for the API module
locals {
  alb_settings = {
    alb_security_group_id      = module.security.api_alb_security_group_id
    subnet_ids                 = module.networking.private_subnet_ids
    enable_deletion_protection = false ## Will be true in prod
  }
}

locals {
  alb_lambda_permission = {
    function_name       = local.function_names["api"]
    function_alias_name = module.compute.api_lambda_function_alias_name
    function_alias_arn  = module.compute.api_lambda_function_alias_arn
  }
}

locals {
  alb_listener_settings = {
    alb_ssl_policy         = "ELBSecurityPolicy-TLS13-1-2-Res-PQ-2025-09"
    server_certificate_arn = module.security.acm_certificate_arn
  }
}

locals {
  api_zone_settings = {
    private_zone_id = module.networking.private_zone_id
    api_fqdn        = local.api_dns_name
  }
}
