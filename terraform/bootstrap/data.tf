data "aws_partition" "current" {}
data "aws_caller_identity" "current" {}
data "aws_iam_openid_connect_provider" "github" {
  url = local.github_oidc_url
}
