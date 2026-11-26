output "rollback_alarm_names" {
  description = "Alarms the CodeDeploy deployment group watches."
  value       = [aws_cloudwatch_metric_alarm.lambda_errors.alarm_name, aws_cloudwatch_metric_alarm.alb_5xx.alarm_name]
}
