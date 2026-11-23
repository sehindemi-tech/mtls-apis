resource "aws_security_group" "lambda_api" {
  name_prefix = "${local.name_prefix}-lambda-api-sg-"
  description = "API function SG"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${local.name_prefix}-lambda-api-sg"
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
