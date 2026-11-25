output "alb_arn" {
  description = "ALB ARN."
  value       = aws_lb.api.arn
}

output "alb_arn_suffix" {
  description = "ALB ARN "
  value       = aws_lb.api.arn_suffix
}

output "alb_dns_name" {
  description = "ALB DNS name."
  value       = aws_lb.api.dns_name
}
