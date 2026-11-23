module "networking" {
  source            = "../../modules/networking"
  vpc_settings      = var.vpc_settings
  private_zone_name = var.private_zone_name
}

module "security" {
  source                   = "../../modules/security"
  kms_deletion_window_days = local.kms_deletion_window_days
  log_group_names          = local.log_group_names
}
