# storage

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
| [aws_s3_bucket.this](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/s3_bucket) | resource |
| [aws_s3_bucket_lifecycle_configuration.this](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/s3_bucket_lifecycle_configuration) | resource |
| [aws_s3_bucket_ownership_controls.this](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/s3_bucket_ownership_controls) | resource |
| [aws_s3_bucket_policy.this](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/s3_bucket_policy) | resource |
| [aws_s3_bucket_public_access_block.this](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/s3_bucket_public_access_block) | resource |
| [aws_s3_bucket_server_side_encryption_configuration.this](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/s3_bucket_server_side_encryption_configuration) | resource |
| [aws_s3_bucket_versioning.this](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/s3_bucket_versioning) | resource |
| [aws_s3_object.ca](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/s3_object) | resource |
| [aws_iam_policy_document.bucket](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/data-sources/iam_policy_document) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_bucket"></a> [bucket](#input\_bucket) | The S3 bucket configurations. | <pre>map(object({<br/>    name                               = string<br/>    versioned                          = bool<br/>    expiration_days                    = number<br/>    noncurrent_version_expiration_days = number<br/>    force_destroy                      = bool<br/>  }))</pre> | n/a | yes |
| <a name="input_ca_certificate_pem"></a> [ca\_certificate\_pem](#input\_ca\_certificate\_pem) | The CA certificate in PEM format | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_ca_bundle_key"></a> [ca\_bundle\_key](#output\_ca\_bundle\_key) | Object key of the CA bundle. |
| <a name="output_ca_bundle_version_id"></a> [ca\_bundle\_version\_id](#output\_ca\_bundle\_version\_id) | Object version of the CA bundle. The trust store pins it. |
| <a name="output_truststore_bucket"></a> [truststore\_bucket](#output\_truststore\_bucket) | Bucket holding the CA bundle. |
<!-- END_TF_DOCS -->
