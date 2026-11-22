module "networking" {
  source            = "../../modules/networking"
  vpc_settings      = var.vpc_settings
  private_zone_name = var.private_zone_name
}
