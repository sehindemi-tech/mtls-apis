resource "aws_route53_resolver_firewall_domain_list" "allowed" {
  name    = "${local.name_prefix}-dns-allowed"
  domains = var.dns_firewall_allowed_domains
}

resource "aws_route53_resolver_firewall_domain_list" "blocked" {
  name    = "${local.name_prefix}-dns-blocked"
  domains = ["*."]
}

resource "aws_route53_resolver_firewall_rule_group" "egress" {
  name = "${local.name_prefix}-dns-egress"
}

resource "aws_route53_resolver_firewall_rule" "allow_known" {
  name                    = "${local.name_prefix}-allow-aws-and-private-zone"
  action                  = "ALLOW"
  firewall_domain_list_id = aws_route53_resolver_firewall_domain_list.allowed.id
  firewall_rule_group_id  = aws_route53_resolver_firewall_rule_group.egress.id
  priority                = 100
}

resource "aws_route53_resolver_firewall_rule" "everything_else" {
  name                    = "${local.name_prefix}-everything-else"
  action                  = "BLOCK"
  block_response          = "NXDOMAIN"
  firewall_domain_list_id = aws_route53_resolver_firewall_domain_list.blocked.id
  firewall_rule_group_id  = aws_route53_resolver_firewall_rule_group.egress.id
  priority                = 200
}

resource "aws_route53_resolver_firewall_rule_group_association" "vpc" {
  name                   = "${local.name_prefix}-dns-egress"
  firewall_rule_group_id = aws_route53_resolver_firewall_rule_group.egress.id
  vpc_id                 = var.vpc_id
  priority               = 101
  mutation_protection    = "DISABLED"

  depends_on = [
    aws_route53_resolver_firewall_rule.allow_known,
    aws_route53_resolver_firewall_rule.everything_else,
  ]
}
