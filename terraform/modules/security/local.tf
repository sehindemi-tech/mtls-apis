locals {
  org = "sehindemi-tech"
  # project     = "mtls-private-api"
  region      = "eu-west-2"
  partition   = data.aws_partition.current.partition
  name_prefix = var.name_prefix
  account_id  = data.aws_caller_identity.current.account_id
}

locals {
  log_group_arns = {
    for role, name in var.log_group_names :
    role => "arn:${local.partition}:logs:${local.region}:${local.account_id}:log-group:${name}"
  }
}
