resource "aws_s3_bucket" "terraform_states" {
  for_each = var.s3_bucket_settings

  bucket        = "${each.key}-${data.aws_caller_identity.current.account_id}"
  force_destroy = each.value.force_destroy

  lifecycle {
    prevent_destroy = true
  }

  tags = {
    Name        = each.value.name
    Description = each.value.description
  }
}

resource "aws_s3_bucket_versioning" "terraform_states_versioning" {
  for_each = var.s3_bucket_settings

  bucket = aws_s3_bucket.terraform_states[each.key].id
  versioning_configuration {
    status = each.value.versioning ? "Enabled" : "Suspended"
  }
}

resource "aws_s3_bucket_public_access_block" "terraform_state_public_access_block" {
  for_each = var.s3_bucket_settings

  bucket                  = aws_s3_bucket.terraform_states[each.key].id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "terraform_state_ownership" {
  for_each = aws_s3_bucket.terraform_states

  bucket = each.value.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state_server_side_kms" {
  for_each = var.s3_bucket_settings

  bucket = aws_s3_bucket.terraform_states[each.key].id

  rule {
    blocked_encryption_types = ["SSE-C"]
    bucket_key_enabled       = false

    apply_server_side_encryption_by_default {
      sse_algorithm     = each.value.sse_algorithm
      kms_master_key_id = aws_kms_key.state_kms.key_id
    }
  }
}
resource "aws_s3_bucket_lifecycle_configuration" "terraform_state_lifecyle" {
  for_each = aws_s3_bucket.terraform_states

  bucket = each.value.id

  rule {
    id     = "state-versions"
    status = "Enabled"

    filter {}

    noncurrent_version_expiration {
      noncurrent_days = 7
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }

  depends_on = [aws_s3_bucket_versioning.terraform_states_versioning]
}

resource "aws_s3_bucket_policy" "terraform_state_bucket_policy" {
  for_each = aws_s3_bucket.terraform_states

  bucket = each.value.id
  policy = data.aws_iam_policy_document.state_bucket[each.key].json
}
