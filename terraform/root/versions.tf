# Purpose: pin Terraform and the AWS provider. The backend is partial:
# real runs pass bucket, key, and lock settings at init time, and validation never touches state.
terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.80"
    }
  }

  backend "s3" {}
}
