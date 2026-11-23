data "aws_iam_policy_document" "log_delivery" {
  statement {
    sid     = "VendedLogDelivery"
    effect  = "Allow"
    actions = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = [
      for role in ["dns", "alb_access", "alb_connection"] : "${aws_cloudwatch_log_group.this[role].arn}:log-stream:*"
    ]

    principals {
      type        = "Service"
      identifiers = ["delivery.logs.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [local.account_id]
    }

    condition {
      test     = "ArnLike"
      variable = "aws:SourceArn"
      values   = ["arn:${local.partition}:logs:${local.region}:${local.account_id}:*"]
    }
  }
}

resource "aws_cloudwatch_log_resource_policy" "vended_log_delivery" {
  policy_name     = "${local.name_prefix}-vended-log-delivery"
  policy_document = data.aws_iam_policy_document.log_delivery.json
}

resource "aws_route53_resolver_query_log_config" "vpc_dns_log" {
  name            = "${local.name_prefix}-resolver-queries"
  destination_arn = aws_cloudwatch_log_group.this["dns"].arn

  depends_on = [aws_cloudwatch_log_resource_policy.vended_log_delivery]
}

resource "aws_route53_resolver_query_log_config_association" "vpc_dns_logs" {
  resolver_query_log_config_id = aws_route53_resolver_query_log_config.vpc_dns_log.id
  resource_id                  = var.vpc_id
}
