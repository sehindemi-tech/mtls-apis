# compute

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | ~> 1.16.0 |
| <a name="requirement_archive"></a> [archive](#requirement\_archive) | 2.8.1 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | 6.36.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_archive"></a> [archive](#provider\_archive) | 2.8.1 |
| <a name="provider_aws"></a> [aws](#provider\_aws) | 6.36.0 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [aws_codedeploy_app.api](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/codedeploy_app) | resource |
| [aws_codedeploy_deployment_group.api](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/codedeploy_deployment_group) | resource |
| [aws_lambda_alias.api](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/lambda_alias) | resource |
| [aws_lambda_function.api](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/lambda_function) | resource |
| [aws_lambda_function.pre_traffic](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/lambda_function) | resource |
| [aws_lambda_function.probe](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/lambda_function) | resource |
| [archive_file.api](https://registry.terraform.io/providers/hashicorp/archive/2.8.1/docs/data-sources/file) | data source |
| [archive_file.pre_traffic](https://registry.terraform.io/providers/hashicorp/archive/2.8.1/docs/data-sources/file) | data source |
| [archive_file.probe](https://registry.terraform.io/providers/hashicorp/archive/2.8.1/docs/data-sources/file) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_api_lambda_settings"></a> [api\_lambda\_settings](#input\_api\_lambda\_settings) | Settings for the API Lambda function | <pre>object({<br/>    function_name = string<br/>    source_dir    = string<br/>    api_role_arn  = string<br/>    runtime       = string<br/>    memory_size   = number<br/><br/>    timeout_seconds = number<br/>    vpc_config = object({<br/>      subnet_ids         = list(string)<br/>      security_group_ids = list(string)<br/>    })<br/>    environment = object({<br/>      variables = object({<br/>        CONFIG_SECRET_ARN = string<br/>      })<br/>    })<br/>    logging_config = object({<br/>      log_format            = string<br/>      application_log_level = string<br/>      system_log_level      = string<br/>      log_group             = string<br/>    })<br/>  })</pre> | n/a | yes |
| <a name="input_code_deploy_app_name"></a> [code\_deploy\_app\_name](#input\_code\_deploy\_app\_name) | The name of the CodeDeploy application. | `string` | n/a | yes |
| <a name="input_code_deploy_pre_traffic_setting"></a> [code\_deploy\_pre\_traffic\_setting](#input\_code\_deploy\_pre\_traffic\_setting) | Settings for the CodeDeploy pre-traffic Lambda hook | <pre>object({<br/>    pre_traffic_source_dir = string<br/>    function_name          = string<br/>    pre_traffic_role_arn   = string<br/><br/>    environment = object({<br/>      variables = object({<br/>        smoke_test_subject = string<br/>      })<br/>    })<br/><br/>    logging_config = object({<br/>      application_log_level = string<br/>      system_log_level      = string<br/>      log_group             = string<br/>    })<br/>  })</pre> | n/a | yes |
| <a name="input_codedeploy_deployment_group_settings"></a> [codedeploy\_deployment\_group\_settings](#input\_codedeploy\_deployment\_group\_settings) | The name of the CodeDeploy deployment group for the API | <pre>object({<br/>    deployment_group_name  = string<br/>    service_role_arn       = string<br/>    deployment_config_name = string<br/>    alarm_configuration = object({<br/>      rollback_alarm_name = list(string)<br/>    })<br/>  })</pre> | n/a | yes |
| <a name="input_probe_lambda_settings"></a> [probe\_lambda\_settings](#input\_probe\_lambda\_settings) | Settings for the probe Lambda function | <pre>object({<br/><br/>    function_name    = string<br/>    probe_source_dir = string<br/>    probe_role_arn   = string<br/><br/>    vpc_config = object({<br/>      subnet_ids              = list(string)<br/>      probe_security_group_id = string<br/>    })<br/><br/>    environment = object({<br/>      variables = object({<br/>        API_HOST               = string<br/>        CREDENTIALS_SECRET_ARN = string<br/>      })<br/>    })<br/><br/>    logging_config = object({<br/>      application_log_level = string<br/>      system_log_level      = string<br/>      log_group             = string<br/>    })<br/><br/>    runtime         = string<br/>    memory_size     = number<br/>    timeout_seconds = number<br/>  })</pre> | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_api_lambda_function_alias_arn"></a> [api\_lambda\_function\_alias\_arn](#output\_api\_lambda\_function\_alias\_arn) | The alias ARN of the Probe Lambda function. |
| <a name="output_api_lambda_function_alias_name"></a> [api\_lambda\_function\_alias\_name](#output\_api\_lambda\_function\_alias\_name) | The alias name of the API Lambda function. |
| <a name="output_api_lambda_function_arn"></a> [api\_lambda\_function\_arn](#output\_api\_lambda\_function\_arn) | The ARN of the API Lambda function. |
| <a name="output_api_lambda_function_name"></a> [api\_lambda\_function\_name](#output\_api\_lambda\_function\_name) | The name of the API Lambda function. |
| <a name="output_codedeploy_app_name"></a> [codedeploy\_app\_name](#output\_codedeploy\_app\_name) | The name of the CodeDeploy application. |
| <a name="output_deployment_group_name"></a> [deployment\_group\_name](#output\_deployment\_group\_name) | The name of the CodeDeploy deployment group. |
| <a name="output_function_version"></a> [function\_version](#output\_function\_version) | The version of the API Lambda function. |
| <a name="output_pre_traffic_function_name"></a> [pre\_traffic\_function\_name](#output\_pre\_traffic\_function\_name) | The name of the pre-traffic Lambda function. |
| <a name="output_probe_function_name"></a> [probe\_function\_name](#output\_probe\_function\_name) | The name of the probe Lambda function. |
<!-- END_TF_DOCS -->
