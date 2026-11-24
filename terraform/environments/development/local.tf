locals {
  # org         = "sehindemi-tech"
  organization = "Sehindemi Tech"
  workload     = "mtls-private-api"
  project      = "mtls-private-api"
  environment  = "development"
  region       = "eu-west-2"
  # partition   = data.aws_partition.current.partition
  name_prefix = "${local.workload}-${local.environment}"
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
  private_zone_name = "sehindemi-tech.internal"
}

##Security
locals {
  kms_deletion_window_days = 7
  # api_fqdn                 = "api.${local.private_zone_name}"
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
    server_common_name  = "api.${local.private_zone_name}"
    server_dns_names    = ["api.${local.private_zone_name}"]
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
