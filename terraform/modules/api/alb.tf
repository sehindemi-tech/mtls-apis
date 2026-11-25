resource "aws_lb" "api" {
  name               = "${var.name_prefix}-alb"
  load_balancer_type = "application"
  internal           = true
  ip_address_type    = "ipv4"
  security_groups    = [var.alb_settings.alb_security_group_id]
  subnets            = var.alb_settings.subnet_ids

  drop_invalid_header_fields = true
  idle_timeout               = 60

  enable_deletion_protection = var.alb_settings.enable_deletion_protection
}

resource "aws_lb_target_group" "api" {
  name                               = "${var.name_prefix}-alb-tg"
  target_type                        = "lambda"
  lambda_multi_value_headers_enabled = false
}

resource "aws_lambda_permission" "alb" {
  statement_id   = "AllowInvokeFromAlbTargetGroup"
  action         = "lambda:InvokeFunction"
  function_name  = var.alb_lambda_permission.function_name
  qualifier      = var.alb_lambda_permission.function_alias_name
  principal      = "elasticloadbalancing.amazonaws.com"
  source_arn     = aws_lb_target_group.api.arn
  source_account = local.account_id
}

resource "aws_lb_target_group_attachment" "api" {
  target_group_arn = aws_lb_target_group.api.arn
  target_id        = var.alb_lambda_permission.function_alias_name

  depends_on = [aws_lambda_permission.alb]
}
