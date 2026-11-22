locals {
  # org         = "sehindemi-tech"
  workload    = "mtls-private-api"
  project     = "mtls-private-api"
  environment = "development"
  region      = "eu-west-2"
  # partition   = data.aws_partition.current.partition
  # name_prefix       = "${local.workload}-${local.environment}"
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
