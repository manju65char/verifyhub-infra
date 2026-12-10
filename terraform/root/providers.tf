# Purpose: the AWS provider for this environment.
# allowed_account_ids makes Terraform refuse to run against any other account.
provider "aws" {
  region              = var.region
  allowed_account_ids = [var.account_id]

  default_tags {
    tags = local.tags
  }
}
