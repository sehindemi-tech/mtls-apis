locals {
  org         = "sehindemi-tech"
  workload    = "mtls-private-api"
  project     = "mtls-private-api"
  environment = "dev"
  region      = "eu-west-2"
  partition   = data.aws_partition.current.partition
  # name_prefix       = "${local.workload}-${local.environment}"
  github_oidc_url = "https://token.actions.githubusercontent.com"
}

locals {
  tags = {
    Environment = local.environment
    Project     = local.workload
    Owner       = "Sehindemi"
    Region      = local.region
    ManagedBy   = "terraform"
  }
}

locals {
  ci_roles = {
    terraform_plan = {
      description    = "Read-only terraform plan"
      subjects       = ["repo:${local.org}@200602600/mtls-apis@1466540143:environment:development"]
      managed_policy = "ReadOnlyAccess"
    }
    terraform_apply = {
      description    = "terraform apply role}"
      subjects       = ["repo:${local.org}@200602600/mtls-apis@1466540143:environment:development"]
      managed_policy = "AdministratorAccess"
    }
    terraform_destroy = {
      description    = "terraform destroy role"
      subjects       = ["repo:${local.org}@200602600/mtls-apis@1466540143:environment:development"]
      managed_policy = "AdministratorAccess"
    }
  }
}
