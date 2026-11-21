resource "aws_kms_key" "state_kms" {
  description             = var.state_s3_kms_key.description
  enable_key_rotation     = var.state_s3_kms_key.enable_key_rotation
  deletion_window_in_days = var.state_s3_kms_key.deletion_window_in_days
  policy                  = data.aws_iam_policy_document.state_key.json

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_kms_alias" "state_kms" {
  name          = "alias/${local.project}-tfstate"
  target_key_id = aws_kms_key.state_kms.key_id
}
