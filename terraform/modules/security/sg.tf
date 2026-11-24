resource "aws_security_group" "lambda_api" {
  name_prefix = "${local.name_prefix}-lambda-api-sg-"
  description = "API function SG"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${local.name_prefix}-lambda-api-sg"
  }

  lifecycle {
    create_before_destroy = true
  }
}


resource "aws_vpc_security_group_egress_rule" "lambda_api_egress_to_vpc_endpoints" {
  security_group_id            = aws_security_group.lambda_api.id
  description                  = "HTTPS traffic to interface endpoints only"
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
  referenced_security_group_id = var.endpoint_security_group_id
}

resource "aws_vpc_security_group_ingress_rule" "vpc_endpoints_ingress_from_lambda_api" {
  security_group_id            = var.endpoint_security_group_id
  description                  = "Ingress from Lambda API"
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
  referenced_security_group_id = aws_security_group.lambda_api.id
}


resource "aws_security_group" "lambda_probe" {
  name_prefix = "${local.name_prefix}-lambda-probe-sg-"
  description = "mTLS probe function"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${local.name_prefix}-lambda-probe-sg"
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_egress_rule" "lambda_probe_to_endpoints" {
  security_group_id            = aws_security_group.lambda_probe.id
  description                  = "HTTPS to interface endpoints"
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
  referenced_security_group_id = var.endpoint_security_group_id
}

resource "aws_vpc_security_group_egress_rule" "lambda_probe_to_alb" {
  security_group_id            = aws_security_group.lambda_probe.id
  description                  = "HTTPS to the internal ALB"
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
  referenced_security_group_id = aws_security_group.alb.id
}

resource "aws_vpc_security_group_ingress_rule" "endpoints_from_lambda_probe" {
  security_group_id            = var.endpoint_security_group_id
  description                  = "HTTPS from ${var.function_names["probe"]}"
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
  referenced_security_group_id = aws_security_group.lambda_probe.id
}



####ALB sg

resource "aws_security_group" "alb" {
  name        = "${local.name_prefix}-alb"
  description = "Internal ALB"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${local.name_prefix}-alb"
  }
  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_ingress_rule" "alb_ingress_from_lambda_probe" {

  security_group_id            = aws_security_group.alb.id
  description                  = "mTLS HTTPS from approved client network"
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
  referenced_security_group_id = aws_security_group.lambda_probe.id
}
