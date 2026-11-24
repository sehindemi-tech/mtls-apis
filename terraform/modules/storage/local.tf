locals {
  # org         = "sehindemi-tech"
  # project     = "mtls-private-api"
  # region      = data.aws_region.current.name
  # partition   = data.aws_partition.current.partition
  name_prefix = var.name_prefix
  account_id  = data.aws_caller_identity.current.account_id
}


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
