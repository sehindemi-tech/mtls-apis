resource "aws_cloudwatch_metric_alarm" "lambda_errors" {
  alarm_name        = "${var.name_prefix}-lambda-errors"
  alarm_description = "API function raised unhandled errors."

  namespace   = "AWS/Lambda"
  metric_name = "Errors"
  dimensions = {
    FunctionName = var.function_name
  }

  statistic          = "Sum"
  period             = 300
  evaluation_periods = 1

  threshold           = 1
  treat_missing_data  = "notBreaching"
  comparison_operator = "GreaterThanOrEqualToThreshold"

  alarm_actions = [aws_sns_topic.alarms.arn]
  ok_actions    = [aws_sns_topic.alarms.arn]
}

resource "aws_cloudwatch_metric_alarm" "alb_5xx" {
  alarm_name          = "${var.name_prefix}-alb-5xx"
  alarm_description   = "5xx responses from the ALB or the function."
  evaluation_periods  = 1
  threshold           = var.alb_5xx_alarm_threshold
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]

  metric_query {
    id          = "total"
    expression  = "FILL(elb,0) + FILL(target,0)"
    label       = "ALB plus target 5xx"
    return_data = true
  }

  metric_query {
    id = "elb"

    metric {
      namespace   = "AWS/ApplicationELB"
      metric_name = "HTTPCode_ELB_5XX_Count"
      dimensions = {
        LoadBalancer = var.alb_arn_suffix
      }
      period = 300
      stat   = "Sum"
    }
  }

  metric_query {
    id = "target"

    metric {
      namespace   = "AWS/ApplicationELB"
      metric_name = "HTTPCode_Target_5XX_Count"
      dimensions = {
        LoadBalancer = var.alb_arn_suffix
      }
      period = 300
      stat   = "Sum"
    }
  }
}

resource "aws_cloudwatch_metric_alarm" "tls_negotiation_errors" {
  alarm_name        = "${var.name_prefix}-client-tls-errors"
  alarm_description = "Clients are failing the TLS or mTLS handshake, their certificates are expired or untrusted."
  namespace         = "AWS/ApplicationELB"
  metric_name       = "ClientTLSNegotiationErrorCount"
  dimensions = {
    LoadBalancer = var.alb_arn_suffix
  }
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = var.tls_error_alarm_threshold
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]
}

resource "aws_cloudwatch_metric_alarm" "server_certificate_expiry" {
  alarm_name        = "${var.name_prefix}-server-cert-expiry"
  alarm_description = "Server certificate is close to expiry, Renew it before it expires."
  namespace         = "AWS/CertificateManager"
  metric_name       = "DaysToExpiry"
  dimensions = {
    CertificateArn = var.server_certificate_arn
  }
  statistic           = "Minimum"
  period              = 86400
  evaluation_periods  = 1
  threshold           = var.server_certificate_expiry_alarm_days
  comparison_operator = "LessThanThreshold"
  treat_missing_data  = "missing"
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]
}
