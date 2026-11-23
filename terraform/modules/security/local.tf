locals {
  # org         = "sehindemi-tech"
  workload = "mtls-private-api"
  # project     = "mtls-private-api"
  environment = "dev"
  region      = "eu-west-2"
  partition   = data.aws_partition.current.partition
  name_prefix = "${local.workload}-${local.environment}"
  account_id  = data.aws_caller_identity.current.account_id
}

locals {
  log_group_arns = {
    for role, name in var.log_group_names :
    role => "arn:${local.partition}:logs:${local.region}:${local.account_id}:log-group:${name}"
  }
}
