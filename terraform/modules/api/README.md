# api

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
| [aws_lambda_permission.alb](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/lambda_permission) | resource |
| [aws_lb.api](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/lb) | resource |
| [aws_lb_listener.https](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/lb_listener) | resource |
| [aws_lb_target_group.api](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/lb_target_group) | resource |
| [aws_lb_target_group_attachment.api](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/lb_target_group_attachment) | resource |
| [aws_lb_trust_store.ca](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/lb_trust_store) | resource |
| [aws_route53_record.api](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/route53_record) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/data-sources/caller_identity) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_alb_lambda_permission"></a> [alb\_lambda\_permission](#input\_alb\_lambda\_permission) | The settings for the ALB Lambda permission. | <pre>object({<br/>    function_name       = string<br/>    function_alias_name = string<br/>    function_alias_arn  = string<br/>  })</pre> | n/a | yes |
| <a name="input_alb_listener_settings"></a> [alb\_listener\_settings](#input\_alb\_listener\_settings) | The settings for the ALB listener. | <pre>object({<br/>    alb_ssl_policy         = string<br/>    server_certificate_arn = string<br/>  })</pre> | n/a | yes |
| <a name="input_alb_settings"></a> [alb\_settings](#input\_alb\_settings) | The settings for the API ALB. | <pre>object({<br/>    alb_security_group_id      = string<br/>    subnet_ids                 = list(string)<br/>    enable_deletion_protection = bool<br/>  })</pre> | n/a | yes |
| <a name="input_api_zone_settings"></a> [api\_zone\_settings](#input\_api\_zone\_settings) | The settings for the API Route 53 zone. | <pre>object({<br/>    private_zone_id = string<br/>    api_fqdn        = string<br/>  })</pre> | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Prefix for every resource name in this module. | `string` | n/a | yes |
| <a name="input_truststore_settings"></a> [truststore\_settings](#input\_truststore\_settings) | The truststore settings containing the CA certificate in PEM format. | <pre>object({<br/>    ca_certificate_pem                       = string<br/>    ca_certificates_bundle_s3_bucket         = string<br/>    ca_certificates_bundle_s3_key            = string<br/>    ca_certificates_bundle_s3_object_version = string<br/>  })</pre> | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_alb_arn"></a> [alb\_arn](#output\_alb\_arn) | ALB ARN. |
| <a name="output_alb_arn_suffix"></a> [alb\_arn\_suffix](#output\_alb\_arn\_suffix) | ALB ARN |
| <a name="output_alb_dns_name"></a> [alb\_dns\_name](#output\_alb\_dns\_name) | ALB DNS name. |
<!-- END_TF_DOCS -->
