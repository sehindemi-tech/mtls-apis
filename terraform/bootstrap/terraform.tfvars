account_id = "441336784821"

s3_bucket_settings = {
  mtls-private-api-bootstrap-state = {
    name          = "mtls-private-api-bootstrap-state"
    force_destroy = true
    description   = "S3 bucket for storing Terraform bootstrap state"
    versioning    = true
    sse_algorithm = "aws:kms"
  }

  mtls-private-api-state = {
    name          = "mtls-private-api-terraform-state"
    force_destroy = true
    description   = "S3 bucket for storing Terraform state"
    versioning    = true
    sse_algorithm = "aws:kms"
  }
}

state_s3_kms_key = {
  description             = "This key is used to encrypt terraform S3 Bucket objects"
  deletion_window_in_days = 7
  enable_key_rotation     = true
}
