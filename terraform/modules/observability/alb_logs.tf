locals {
  alb_log_types = {
    access     = "ALB_ACCESS_LOGS"
    connection = "ALB_CONNECTION_LOGS"
  }
}

resource "aws_cloudwatch_log_delivery_source" "alb" {
  for_each = local.alb_log_types

  name         = "${var.name_prefix}-alb-${each.key}"
  log_type     = each.value
  resource_arn = var.alb_arn
}

resource "aws_cloudwatch_log_delivery_destination" "alb" {
  for_each = local.alb_log_types

  name          = "${var.name_prefix}-alb-${each.key}"
  output_format = "json"

  delivery_destination_configuration {
    destination_resource_arn = aws_cloudwatch_log_group.this["alb_${each.key}"].arn
  }
}

resource "aws_cloudwatch_log_delivery" "alb" {
  for_each = local.alb_log_types

  delivery_source_name     = aws_cloudwatch_log_delivery_source.alb[each.key].name
  delivery_destination_arn = aws_cloudwatch_log_delivery_destination.alb[each.key].arn

  depends_on = [aws_cloudwatch_log_resource_policy.vended_log_delivery]
}
