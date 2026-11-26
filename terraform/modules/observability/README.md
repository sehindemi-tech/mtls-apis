# observability

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | ~> 1.16.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | 6.36.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | 6.36.0 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [aws_cloudwatch_log_delivery.alb](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/cloudwatch_log_delivery) | resource |
| [aws_cloudwatch_log_delivery_destination.alb](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/cloudwatch_log_delivery_destination) | resource |
| [aws_cloudwatch_log_delivery_source.alb](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/cloudwatch_log_delivery_source) | resource |
| [aws_cloudwatch_log_group.this](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/cloudwatch_log_group) | resource |
| [aws_cloudwatch_log_resource_policy.vended_log_delivery](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/cloudwatch_log_resource_policy) | resource |
| [aws_cloudwatch_metric_alarm.alb_5xx](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/cloudwatch_metric_alarm) | resource |
| [aws_cloudwatch_metric_alarm.lambda_errors](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/cloudwatch_metric_alarm) | resource |
| [aws_cloudwatch_metric_alarm.server_certificate_expiry](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/cloudwatch_metric_alarm) | resource |
| [aws_cloudwatch_metric_alarm.tls_negotiation_errors](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/cloudwatch_metric_alarm) | resource |
| [aws_flow_log.vpc](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/flow_log) | resource |
| [aws_route53_resolver_query_log_config.vpc_dns_log](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/route53_resolver_query_log_config) | resource |
| [aws_route53_resolver_query_log_config_association.vpc_dns_logs](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/route53_resolver_query_log_config_association) | resource |
| [aws_sns_topic.alarms](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/sns_topic) | resource |
| [aws_sns_topic_policy.alarms](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/sns_topic_policy) | resource |
| [aws_sns_topic_subscription.email](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/sns_topic_subscription) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/data-sources/caller_identity) | data source |
| [aws_iam_policy_document.alarm_topic](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.log_delivery](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/data-sources/iam_policy_document) | data source |
| [aws_partition.current](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/data-sources/partition) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_alarm_email"></a> [alarm\_email](#input\_alarm\_email) | The email address to receive alarm notifications. | `string` | n/a | yes |
| <a name="input_alb_5xx_alarm_threshold"></a> [alb\_5xx\_alarm\_threshold](#input\_alb\_5xx\_alarm\_threshold) | Threshold for ALB 5xx alarms. | `number` | n/a | yes |
| <a name="input_alb_arn"></a> [alb\_arn](#input\_alb\_arn) | The ARN of the ALB. | `string` | n/a | yes |
| <a name="input_alb_arn_suffix"></a> [alb\_arn\_suffix](#input\_alb\_arn\_suffix) | The ARN suffix of the ALB. | `string` | n/a | yes |
| <a name="input_flow_logs_role_arn"></a> [flow\_logs\_role\_arn](#input\_flow\_logs\_role\_arn) | ARN of the IAM role for VPC flow logs | `string` | n/a | yes |
| <a name="input_function_name"></a> [function\_name](#input\_function\_name) | Name of the Lambda function. | `string` | n/a | yes |
| <a name="input_kms_key_arn"></a> [kms\_key\_arn](#input\_kms\_key\_arn) | ARN of the KMS key to use for encrypting log groups | `string` | n/a | yes |
| <a name="input_log_group_names"></a> [log\_group\_names](#input\_log\_group\_names) | Log group names by role. | `map(string)` | n/a | yes |
| <a name="input_log_retention_days"></a> [log\_retention\_days](#input\_log\_retention\_days) | Number of days to retain logs | `number` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Prefix for every resource name in this module. | `string` | n/a | yes |
| <a name="input_server_certificate_arn"></a> [server\_certificate\_arn](#input\_server\_certificate\_arn) | ARN of the server certificate to monitor for expiry. | `string` | n/a | yes |
| <a name="input_server_certificate_expiry_alarm_days"></a> [server\_certificate\_expiry\_alarm\_days](#input\_server\_certificate\_expiry\_alarm\_days) | Number of days before expiry to trigger the server certificate alarm. | `number` | n/a | yes |
| <a name="input_tls_error_alarm_threshold"></a> [tls\_error\_alarm\_threshold](#input\_tls\_error\_alarm\_threshold) | The threshold for TLS negotiation errors alarm. | `number` | n/a | yes |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | ID of the VPC | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_rollback_alarm_names"></a> [rollback\_alarm\_names](#output\_rollback\_alarm\_names) | Alarms the CodeDeploy deployment group watches. |
<!-- END_TF_DOCS -->
