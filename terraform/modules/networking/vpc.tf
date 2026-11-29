resource "aws_vpc" "this" {
  cidr_block           = var.vpc_settings.vpc_cidr
  enable_dns_support   = var.vpc_settings.enable_dns_support
  enable_dns_hostnames = var.vpc_settings.enable_dns_hostnames

  tags = {
    Name = "${local.name_prefix}-vpc"
  }
}
