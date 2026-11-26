# security

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | ~> 1.16.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | 6.36.0 |
| <a name="requirement_tls"></a> [tls](#requirement\_tls) | >= 4.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | 6.36.0 |
| <a name="provider_tls"></a> [tls](#provider\_tls) | 4.4.2 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [aws_acm_certificate.server_cert](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/acm_certificate) | resource |
| [aws_iam_role.api](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/iam_role) | resource |
| [aws_iam_role.codedeploy](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/iam_role) | resource |
| [aws_iam_role.flow_logs](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/iam_role) | resource |
| [aws_iam_role.pre_traffic](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/iam_role) | resource |
| [aws_iam_role.probe](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/iam_role) | resource |
| [aws_iam_role_policy.api](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy.flow_logs](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy.pre_traffic](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy.probe](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy_attachment.codedeploy](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/iam_role_policy_attachment) | resource |
| [aws_kms_alias.main](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/kms_alias) | resource |
| [aws_kms_key.this](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/kms_key) | resource |
| [aws_route53_resolver_firewall_domain_list.allowed](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/route53_resolver_firewall_domain_list) | resource |
| [aws_route53_resolver_firewall_domain_list.blocked](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/route53_resolver_firewall_domain_list) | resource |
| [aws_route53_resolver_firewall_rule.allow_known](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/route53_resolver_firewall_rule) | resource |
| [aws_route53_resolver_firewall_rule.everything_else](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/route53_resolver_firewall_rule) | resource |
| [aws_route53_resolver_firewall_rule_group.egress](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/route53_resolver_firewall_rule_group) | resource |
| [aws_route53_resolver_firewall_rule_group_association.vpc](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/route53_resolver_firewall_rule_group_association) | resource |
| [aws_secretsmanager_secret.api_allowed_clients](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/secretsmanager_secret) | resource |
| [aws_secretsmanager_secret.client_credentials](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/secretsmanager_secret) | resource |
| [aws_secretsmanager_secret_version.client_credentials](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/secretsmanager_secret_version) | resource |
| [aws_secretsmanager_secret_version.config](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/secretsmanager_secret_version) | resource |
| [aws_security_group.alb](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/security_group) | resource |
| [aws_security_group.lambda_api](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/security_group) | resource |
| [aws_security_group.lambda_probe](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/security_group) | resource |
| [aws_vpc_security_group_egress_rule.lambda_api_egress_to_vpc_endpoints](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/vpc_security_group_egress_rule) | resource |
| [aws_vpc_security_group_egress_rule.lambda_probe_to_alb](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/vpc_security_group_egress_rule) | resource |
| [aws_vpc_security_group_egress_rule.lambda_probe_to_endpoints](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/vpc_security_group_egress_rule) | resource |
| [aws_vpc_security_group_ingress_rule.alb_ingress_from_lambda_probe](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/vpc_security_group_ingress_rule) | resource |
| [aws_vpc_security_group_ingress_rule.endpoints_from_lambda_probe](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/vpc_security_group_ingress_rule) | resource |
| [aws_vpc_security_group_ingress_rule.vpc_endpoints_ingress_from_lambda_api](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/vpc_security_group_ingress_rule) | resource |
| [tls_cert_request.client](https://registry.terraform.io/providers/hashicorp/tls/latest/docs/resources/cert_request) | resource |
| [tls_cert_request.server](https://registry.terraform.io/providers/hashicorp/tls/latest/docs/resources/cert_request) | resource |
| [tls_locally_signed_cert.client](https://registry.terraform.io/providers/hashicorp/tls/latest/docs/resources/locally_signed_cert) | resource |
| [tls_locally_signed_cert.server](https://registry.terraform.io/providers/hashicorp/tls/latest/docs/resources/locally_signed_cert) | resource |
| [tls_private_key.ca](https://registry.terraform.io/providers/hashicorp/tls/latest/docs/resources/private_key) | resource |
| [tls_private_key.client](https://registry.terraform.io/providers/hashicorp/tls/latest/docs/resources/private_key) | resource |
| [tls_private_key.server](https://registry.terraform.io/providers/hashicorp/tls/latest/docs/resources/private_key) | resource |
| [tls_self_signed_cert.ca](https://registry.terraform.io/providers/hashicorp/tls/latest/docs/resources/self_signed_cert) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/data-sources/caller_identity) | data source |
| [aws_iam_policy_document.api](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.codedeploy_assume](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.flow_logs](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.flow_logs_assume_role](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.kms](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.lambda_assume](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.pre_traffic](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.probe](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/data-sources/iam_policy_document) | data source |
| [aws_partition.current](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/data-sources/partition) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_allowed_client_subjects"></a> [allowed\_client\_subjects](#input\_allowed\_client\_subjects) | Client certificate subjects the API function accepts. | `list(string)` | n/a | yes |
| <a name="input_api_function_arn"></a> [api\_function\_arn](#input\_api\_function\_arn) | ARN of the API Lambda function | `string` | n/a | yes |
| <a name="input_ca_cert_settings"></a> [ca\_cert\_settings](#input\_ca\_cert\_settings) | n/a | <pre>object({<br/>    validity_hours      = number<br/>    early_renewal_hours = number<br/>  })</pre> | n/a | yes |
| <a name="input_client_cert_settings"></a> [client\_cert\_settings](#input\_client\_cert\_settings) | n/a | <pre>object({<br/>    validity_hours      = number<br/>    early_renewal_hours = number<br/>    client_common_name  = string<br/>  })</pre> | n/a | yes |
| <a name="input_deployment_group_arn"></a> [deployment\_group\_arn](#input\_deployment\_group\_arn) | ARN of the CodeDeploy deployment group | `string` | n/a | yes |
| <a name="input_dns_firewall_allowed_domains"></a> [dns\_firewall\_allowed\_domains](#input\_dns\_firewall\_allowed\_domains) | List of allowed DNS domains for the firewall | `list(string)` | n/a | yes |
| <a name="input_endpoint_security_group_id"></a> [endpoint\_security\_group\_id](#input\_endpoint\_security\_group\_id) | The ID of the endpoint security group | `string` | n/a | yes |
| <a name="input_function_names"></a> [function\_names](#input\_function\_names) | Mapping of function names | `map(string)` | n/a | yes |
| <a name="input_kms_deletion_window_days"></a> [kms\_deletion\_window\_days](#input\_kms\_deletion\_window\_days) | Number of days before the KMS key is deleted | `number` | n/a | yes |
| <a name="input_log_group_names"></a> [log\_group\_names](#input\_log\_group\_names) | Log group names by role. | `map(string)` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | The name prefix for resources | `string` | n/a | yes |
| <a name="input_server_cert_settings"></a> [server\_cert\_settings](#input\_server\_cert\_settings) | n/a | <pre>object({<br/>    server_common_name  = string<br/>    server_dns_names    = list(string)<br/>    validity_hours      = number<br/>    early_renewal_hours = number<br/>  })</pre> | n/a | yes |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | The ID of the VPC | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_acm_certificate_arn"></a> [acm\_certificate\_arn](#output\_acm\_certificate\_arn) | The ARN of the ACM certificate for the API ALB. |
| <a name="output_api_alb_security_group_id"></a> [api\_alb\_security\_group\_id](#output\_api\_alb\_security\_group\_id) | ID of the security group for the API ALB |
| <a name="output_api_allowed_clients_secret_arn"></a> [api\_allowed\_clients\_secret\_arn](#output\_api\_allowed\_clients\_secret\_arn) | ARN of the API allowed clients configuration secret |
| <a name="output_api_role_arn"></a> [api\_role\_arn](#output\_api\_role\_arn) | ARN of the IAM role for the API Lambda function |
| <a name="output_api_security_group_id"></a> [api\_security\_group\_id](#output\_api\_security\_group\_id) | ID of the security group for the API Lambda function |
| <a name="output_ca_certificate_pem"></a> [ca\_certificate\_pem](#output\_ca\_certificate\_pem) | The CA certificate in PEM format |
| <a name="output_client_credentials_secret_arn"></a> [client\_credentials\_secret\_arn](#output\_client\_credentials\_secret\_arn) | ARN of the client credentials secret |
| <a name="output_codedeploy_service_role_arn"></a> [codedeploy\_service\_role\_arn](#output\_codedeploy\_service\_role\_arn) | ARN of the IAM role for CodeDeploy |
| <a name="output_flow_logs_role_arn"></a> [flow\_logs\_role\_arn](#output\_flow\_logs\_role\_arn) | ARN of the IAM role for VPC flow logs |
| <a name="output_kms_key_arn"></a> [kms\_key\_arn](#output\_kms\_key\_arn) | ARN of the KMS key |
| <a name="output_pre_traffic_role_arn"></a> [pre\_traffic\_role\_arn](#output\_pre\_traffic\_role\_arn) | ARN of the IAM role for the pre-traffic Lambda hook |
| <a name="output_probe_role_arn"></a> [probe\_role\_arn](#output\_probe\_role\_arn) | ARN of the IAM role for the probe Lambda function |
| <a name="output_probe_security_group_id"></a> [probe\_security\_group\_id](#output\_probe\_security\_group\_id) | ID of the security group for the probe Lambda function |
<!-- END_TF_DOCS -->
