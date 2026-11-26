## api execution role

resource "aws_iam_role" "api" {
  name_prefix        = "${var.function_names["api"]}-exec-"
  description        = "Execution role for ${var.function_names["api"]}"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume.json

  lifecycle {
    create_before_destroy = true
  }
}

data "aws_iam_policy_document" "lambda_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}


data "aws_iam_policy_document" "api" {
  statement {
    sid       = "WriteOwnLogStreams"
    effect    = "Allow"
    actions   = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["${local.log_group_arns["api"]}:*"]
  }

  statement {
    sid    = "ManageVpcNetworkInterfaces"
    effect = "Allow"
    actions = [
      "ec2:CreateNetworkInterface",
      "ec2:DescribeNetworkInterfaces",
      "ec2:DescribeSubnets",
      "ec2:DeleteNetworkInterface",
      "ec2:AssignPrivateIpAddresses",
      "ec2:UnassignPrivateIpAddresses"
    ]
    resources = ["*"]
  }

  statement {
    sid       = "ReadConfigSecret"
    effect    = "Allow"
    actions   = ["secretsmanager:GetSecretValue"]
    resources = [aws_secretsmanager_secret.api_allowed_clients.arn]
  }

  statement {
    sid       = "DecryptSecretsViaSecretsManager"
    effect    = "Allow"
    actions   = ["kms:Decrypt"]
    resources = [aws_kms_key.this.arn]

    condition {
      test     = "StringEquals"
      variable = "kms:ViaService"
      values   = ["secretsmanager.${local.region}.amazonaws.com"]
    }
  }
}

resource "aws_iam_role_policy" "api" {
  name_prefix = "runtime-"
  role        = aws_iam_role.api.id
  policy      = data.aws_iam_policy_document.api.json
}


## Probe execution role
resource "aws_iam_role" "probe" {
  name_prefix        = "${var.function_names["probe"]}-ex-"
  description        = "Execution role for mtls-probe"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume.json

  lifecycle {
    create_before_destroy = true
  }
}

data "aws_iam_policy_document" "probe" {
  statement {
    sid       = "WriteOwnLogStreams"
    effect    = "Allow"
    actions   = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["${local.log_group_arns["probe"]}:*"]
  }

  statement {
    sid    = "ManageVpcNetworkInterfaces"
    effect = "Allow"
    actions = [
      "ec2:CreateNetworkInterface",
      "ec2:DescribeNetworkInterfaces",
      "ec2:DescribeSubnets",
      "ec2:DeleteNetworkInterface",
      "ec2:AssignPrivateIpAddresses",
      "ec2:UnassignPrivateIpAddresses"
    ]
    resources = ["*"]
  }

  statement {
    sid       = "ReadClientCredentials"
    effect    = "Allow"
    actions   = ["secretsmanager:GetSecretValue"]
    resources = [aws_secretsmanager_secret.client_credentials.arn]
  }

  statement {
    sid       = "DecryptSecretsViaSecretsManager"
    effect    = "Allow"
    actions   = ["kms:Decrypt"]
    resources = [aws_kms_key.this.arn]

    condition {
      test     = "StringEquals"
      variable = "kms:ViaService"
      values   = ["secretsmanager.${local.region}.amazonaws.com"]
    }
  }
}

resource "aws_iam_role_policy" "probe" {
  name_prefix = "runtime-"
  role        = aws_iam_role.probe.id
  policy      = data.aws_iam_policy_document.probe.json
}


##flow logs
data "aws_iam_policy_document" "flow_logs_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["vpc-flow-logs.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [local.account_id]
    }

    condition {
      test     = "ArnLike"
      variable = "aws:SourceArn"
      values   = ["arn:${local.partition}:ec2:${local.region}:${local.account_id}:vpc-flow-log/*"]
    }
  }
}

resource "aws_iam_role" "flow_logs" {
  name_prefix        = "${local.name_prefix}-flow-logs"
  description        = "Lets VPC Flow Logs write to ${var.log_group_names["flow"]}"
  assume_role_policy = data.aws_iam_policy_document.flow_logs_assume_role.json
}

data "aws_iam_policy_document" "flow_logs" {
  statement {
    sid    = "WriteFlowLogs"
    effect = "Allow"
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "logs:DescribeLogStreams"
    ]

    resources = [
      local.log_group_arns["flow"],
      "${local.log_group_arns["flow"]}:*"
    ]
  }

  statement {
    sid       = "DescribeLogGroups"
    effect    = "Allow"
    actions   = ["logs:DescribeLogGroups"]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "flow_logs" {
  name_prefix = "flow"
  role        = aws_iam_role.flow_logs.id
  policy      = data.aws_iam_policy_document.flow_logs.json
}


###pre traffic Lambda hook
resource "aws_iam_role" "pre_traffic" {
  name_prefix        = "${local.name_prefix}-pre-traffic-exec"
  description        = "Execution role for pre-traffic Lambda hook"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume.json
}

resource "aws_iam_role_policy" "pre_traffic" {
  name   = "runtime"
  role   = aws_iam_role.pre_traffic.id
  policy = data.aws_iam_policy_document.pre_traffic.json
}

data "aws_iam_policy_document" "pre_traffic" {
  statement {
    sid    = "WriteOwnLogStreams"
    effect = "Allow"
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
    resources = ["${local.log_group_arns["pre_traffic"]}:*"]
  }

  statement {
    sid    = "ReadDeploymentTargetAndReportResult"
    effect = "Allow"
    actions = [
      "codedeploy:ListDeploymentTargets",
      "codedeploy:BatchGetDeploymentTargets",
      "codedeploy:PutLifecycleEventHookExecutionStatus",
    ]
    resources = ["*"]
  }

  statement {
    sid       = "InvokeApiVersions"
    effect    = "Allow"
    actions   = ["lambda:InvokeFunction"]
    resources = ["${var.api_function_arn}:*"]
  }
}


### Code Deploy role
resource "aws_iam_role" "codedeploy" {
  name_prefix        = "${var.name_prefix}-codedeploy-"
  description        = "Service role for the ${var.name_prefix} CodeDeploy application"
  assume_role_policy = data.aws_iam_policy_document.codedeploy_assume.json

  lifecycle {
    create_before_destroy = true
  }
}

data "aws_iam_policy_document" "codedeploy_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["codedeploy.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [local.account_id]
    }

    # condition {
    #   test     = "ArnLike"
    #   variable = "aws:SourceArn"
    #   values   = [var.deployment_group_arn]
    # }
  }
}

## managed role without sns actions
resource "aws_iam_role_policy_attachment" "codedeploy" {
  role       = aws_iam_role.codedeploy.name
  policy_arn = "arn:${local.partition}:iam::aws:policy/service-role/AWSCodeDeployRoleForLambdaLimited"
}
