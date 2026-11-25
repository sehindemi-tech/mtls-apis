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
| [aws_lb_trust_store.ca](https://registry.terraform.io/providers/hashicorp/aws/6.36.0/docs/resources/lb_trust_store) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Prefix for every resource name in this module. | `string` | n/a | yes |
| <a name="input_truststore_settings"></a> [truststore\_settings](#input\_truststore\_settings) | The truststore settings containing the CA certificate in PEM format. | <pre>object({<br/>    ca_certificate_pem                       = string<br/>    ca_certificates_bundle_s3_bucket         = string<br/>    ca_certificates_bundle_s3_key            = string<br/>    ca_certificates_bundle_s3_object_version = string<br/>  })</pre> | n/a | yes |

## Outputs

No outputs.
<!-- END_TF_DOCS -->
