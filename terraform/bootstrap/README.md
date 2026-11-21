# bootstrap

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
| [aws_iam_role.ci](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/iam_role) | resource |
| [aws_iam_role_policy.ci_guardrails](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy.plan_reads](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy_attachment.ci_managed](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/iam_role_policy_attachment) | resource |
| [aws_kms_alias.state_kms](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/kms_alias) | resource |
| [aws_kms_key.state_kms](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/kms_key) | resource |
| [aws_s3_bucket.terraform_states](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/s3_bucket) | resource |
| [aws_s3_bucket_lifecycle_configuration.terraform_state_lifecyle](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/s3_bucket_lifecycle_configuration) | resource |
| [aws_s3_bucket_ownership_controls.terraform_state_ownership](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/s3_bucket_ownership_controls) | resource |
| [aws_s3_bucket_policy.terraform_state_bucket_policy](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/s3_bucket_policy) | resource |
| [aws_s3_bucket_public_access_block.terraform_state_public_access_block](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/s3_bucket_public_access_block) | resource |
| [aws_s3_bucket_server_side_encryption_configuration.terraform_state_server_side_kms](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/s3_bucket_server_side_encryption_configuration) | resource |
| [aws_s3_bucket_versioning.terraform_states_versioning](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/s3_bucket_versioning) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/data-sources/caller_identity) | data source |
| [aws_iam_openid_connect_provider.github](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/data-sources/iam_openid_connect_provider) | data source |
| [aws_iam_policy_document.ci_guardrails](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.ci_trust](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.plan_reads](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.state_bucket](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.state_key](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/data-sources/iam_policy_document) | data source |
| [aws_partition.current](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/data-sources/partition) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_account_id"></a> [account\_id](#input\_account\_id) | The AWS account ID | `string` | n/a | yes |
| <a name="input_s3_bucket_settings"></a> [s3\_bucket\_settings](#input\_s3\_bucket\_settings) | The S3 bucket settings for the project | <pre>map(object({<br/>    name          = string<br/>    force_destroy = optional(bool, false)<br/>    description   = optional(string)<br/>    versioning    = optional(bool, true)<br/>    sse_algorithm = optional(string, "aws:kms")<br/>  }))</pre> | n/a | yes |
| <a name="input_state_s3_kms_key"></a> [state\_s3\_kms\_key](#input\_state\_s3\_kms\_key) | The settings for the state S3 KMS key | <pre>object({<br/>    description             = string<br/>    deletion_window_in_days = number<br/>    enable_key_rotation     = bool<br/>  })</pre> | n/a | yes |

## Outputs

No outputs.
<!-- END_TF_DOCS -->
