resource "aws_route53_zone" "private" {
  name    = "${local.environment}.${var.private_zone_name}"
  comment = "${local.name_prefix} private zone."

  vpc {
    vpc_id = aws_vpc.this.id
  }

  tags = {
    Name = "${local.name_prefix}-private-zone"
  }
}
