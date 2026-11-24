locals {
  # org         = "sehindemi-tech"
  # project     = "mtls-private-api"
  # region      = "eu-west-2"
  # partition   = data.aws_partition.current.partition
  name_prefix = var.name_prefix
  account_id  = data.aws_caller_identity.current.account_id
}

locals {
  az_ids          = sort(var.vpc_settings.availability_zone_names)
  az_index        = { for index, az in local.az_ids : az => index }
  private_newbits = (var.vpc_settings.private_netmask_length - tonumber(split("/", var.vpc_settings.vpc_cidr)[1]))
}

locals {
  vpc_endpoint_interface_services = ["secretsmanager"]
}
