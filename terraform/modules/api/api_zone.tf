resource "aws_route53_record" "api" {
  zone_id = var.api_zone_settings.private_zone_id
  name    = var.api_zone_settings.api_fqdn
  type    = "A"

  alias {
    name                   = aws_lb.api.dns_name
    zone_id                = aws_lb.api.zone_id
    evaluate_target_health = false
  }
}
