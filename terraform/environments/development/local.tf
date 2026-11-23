locals {
  # org         = "sehindemi-tech"
  workload    = "mtls-private-api"
  project     = "mtls-private-api"
  environment = "development"
  region      = "eu-west-2"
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

##Security
locals {
  kms_deletion_window_days = 7
}

locals {
  log_group_names = {
    flow           = "/${local.name_prefix}/vpc-flow-logs"
    dns            = "/${local.name_prefix}/resolver-query-logs"
    alb_access     = "/${local.name_prefix}/alb-access-logs"
    alb_connection = "/${local.name_prefix}/alb-connection-logs"
  }
}
