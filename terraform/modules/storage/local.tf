locals {
  # org         = "sehindemi-tech"
  workload = "mtls-private-api"
  # project     = "mtls-private-api"
  environment = var.environment
  # region      = data.aws_region.current.name
  # partition   = data.aws_partition.current.partition
  name_prefix = "${local.workload}-${local.environment}"
  account_id  = data.aws_caller_identity.current.account_id
}


locals {
  buckets = {
    truststore = {
      name                               = "${local.name_prefix}-truststore-${local.account_id}"
      versioned                          = true
      expiration_days                    = 7
      noncurrent_version_expiration_days = 7
      force_destroy                      = true ## Will be false in prod
    }
  }
}
