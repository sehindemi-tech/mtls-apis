resource "aws_iam_role" "ci" {
  for_each = local.ci_roles

  name                 = "${local.project}-${each.key}"
  description          = each.value.description
  assume_role_policy   = data.aws_iam_policy_document.ci_trust[each.key].json
  max_session_duration = 3600
}

data "aws_iam_policy_document" "ci_trust" {
  for_each = local.ci_roles

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [data.aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = each.value.subjects
    }
  }
}

resource "aws_iam_role_policy_attachment" "ci_managed" {
  for_each = local.ci_roles

  role       = aws_iam_role.ci[each.key].name
  policy_arn = "arn:aws:iam::aws:policy/${each.value.managed_policy}"
}

###CI Guard Rails
resource "aws_iam_role_policy" "ci_guardrails" {
  for_each = local.ci_roles

  name   = "guardrails"
  role   = aws_iam_role.ci[each.key].id
  policy = data.aws_iam_policy_document.ci_guardrails.json
}

data "aws_iam_policy_document" "ci_guardrails" {
  statement {
    sid    = "ProtectStateBucket"
    effect = "Deny"
    actions = [
      "s3:DeleteBucket",
      "s3:DeleteBucketPolicy",
      "s3:PutBucketPolicy",
      "s3:PutBucketVersioning",
      "s3:PutLifecycleConfiguration",
      "s3:PutEncryptionConfiguration",
      "s3:PutBucketPublicAccessBlock",
      "s3:DeleteObjectVersion",
    ]
    resources = concat(
      [for bucket in aws_s3_bucket.terraform_states : bucket.arn],
      [for bucket in aws_s3_bucket.terraform_states : "${bucket.arn}/*"]
    )
  }

  statement {
    sid    = "ProtectStateKey"
    effect = "Deny"
    actions = [
      "kms:ScheduleKeyDeletion",
      "kms:DisableKey",
      "kms:PutKeyPolicy",
      "kms:CreateGrant",
      "kms:DisableKeyRotation",
    ]
    resources = [aws_kms_key.state_kms.arn]
  }
}
###Plan Reads Policies

resource "aws_iam_role_policy" "plan_reads" {
  name   = "state-and-secret-refresh"
  role   = aws_iam_role.ci["terraform_plan"].id
  policy = data.aws_iam_policy_document.plan_reads.json
}

data "aws_iam_policy_document" "plan_reads" {
  statement {
    sid       = "ListStateBucket"
    effect    = "Allow"
    actions   = ["s3:ListBucket"]
    resources = [for bucket in aws_s3_bucket.terraform_states : bucket.arn]

    condition {
      test     = "StringLike"
      variable = "s3:prefix"
      values   = ["${local.project}/*"]
    }
  }

  statement {
    sid       = "ReadState"
    effect    = "Allow"
    actions   = ["s3:GetObject"]
    resources = [for bucket in aws_s3_bucket.terraform_states : "${bucket.arn}/${local.project}/*"]
  }

  statement {
    sid       = "DecryptState"
    effect    = "Allow"
    actions   = ["kms:Decrypt", "kms:GenerateDataKey"]
    resources = [aws_kms_key.state_kms.arn]
  }

  statement {
    sid       = "RefreshSecretVersions"
    effect    = "Allow"
    actions   = ["secretsmanager:GetSecretValue"]
    resources = ["arn:${local.partition}:secretsmanager:${local.region}:${var.account_id}:secret:${local.project}/*"]
  }

  statement {
    sid       = "DecryptSecretsViaSecretsManager"
    effect    = "Allow"
    actions   = ["kms:Decrypt"]
    resources = ["arn:${local.partition}:kms:${local.region}:${var.account_id}:key/*"]

    condition {
      test     = "StringEquals"
      variable = "kms:ViaService"
      values   = ["secretsmanager.${local.region}.amazonaws.com"]
    }
  }
}
