# resource "aws_lb" "api" {
#   name               = "${var.name_prefix}-alb"
#   load_balancer_type = "application"
#   internal           = true
#   ip_address_type    = "ipv4"
#   security_groups    = [var.alb_settings.alb_security_group_id]
#   subnets            = var.alb_settings.subnet_ids

#   drop_invalid_header_fields = true
#   desync_mitigation_mode     = "strictest"
#   idle_timeout               = 60

#   enable_deletion_protection = var.alb_settings.enable_deletion_protection
# }

# variable "alb_settings" {
#   description = "The settings for the API ALB."
#   type = object({
#     alb_name                   = string
#     alb_security_group_id      = string
#     subnet_ids                 = list(string)
#     enable_deletion_protection = bool
#   })
# }
