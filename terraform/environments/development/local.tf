locals {
  # org         = "sehindemi-tech"
  organization = "Sehindemi Tech"
  workload     = "mtls-private-api"
  project      = "mtls-private-api"
  environment  = "dev"
  region       = "eu-west-2"
  name_prefix  = "${local.workload}-${local.environment}"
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
    api   = "${local.name_prefix}-api"
    probe = "${local.name_prefix}-probe"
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

#### Observability
locals {
  log_retention_days = 7
}

##Compute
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
}
