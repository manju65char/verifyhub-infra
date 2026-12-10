# Purpose: declare the Terraform and provider versions this module requires.
# Modules never declare a backend; only the root does.
terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.80"
    }
  }
}
