data "aws_iam_policy_document" "interface_endpoint" {
  statement {
    sid       = "OwnAccountPrincipalsOnly"
    effect    = "Allow"
    actions   = ["*"]
    resources = ["*"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:PrincipalAccount"
      values   = [local.account_id]
    }
  }
}

resource "aws_vpc_endpoint" "interface_endpoint" {
  for_each = toset(local.vpc_endpoint_interface_services)

  vpc_id              = aws_vpc.this.id
  service_name        = "com.amazonaws.${data.aws_region.current.region}.${each.value}"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = [for subnet in aws_subnet.private : subnet.id]
  security_group_ids  = [aws_security_group.interface_endpoints.id]
  private_dns_enabled = true
  policy              = data.aws_iam_policy_document.interface_endpoint.json

  tags = {
    Name = "${local.name_prefix}-${each.value}"
  }
}

resource "aws_security_group" "interface_endpoints" {
  name_prefix = "${local.name_prefix}-endpoints-"
  description = "Interface VPC endpoint ENIs"
  vpc_id      = aws_vpc.this.id

  tags = {
    Name = "${local.name_prefix}-endpoints"
  }
  lifecycle {
    create_before_destroy = true
  }
}
