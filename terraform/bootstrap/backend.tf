terraform {
  backend "s3" {
    bucket       = "mtls-private-api-bootstrap-state-441336784821"
    key          = "mtls-private-api/environment/dev/terraform.tfstate"
    region       = "eu-west-2"
    use_lockfile = true
  }
}
