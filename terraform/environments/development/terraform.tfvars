account_id = "441336784821"

###networking
vpc_settings = {
  vpc_cidr                = "10.0.0.0/16"
  availability_zone_names = ["eu-west-2a", "eu-west-2b"]
  enable_dns_support      = true
  enable_dns_hostnames    = true
  private_netmask_length  = 24
}

private_zone_name = "sehindemi-tech.internal"
