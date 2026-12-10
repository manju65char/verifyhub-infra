# Purpose: check the bucket's safety settings with a mock provider.
mock_provider "aws" {}

variables {
  bucket_name = "vh-dev-documents-111111111111"
  kms_key_arn = "arn:aws:kms:ap-south-1:111111111111:key/00000000-0000-0000-0000-000000000000"
}

run "public_access_is_blocked" {
  command = plan
  assert {
    condition     = aws_s3_bucket_public_access_block.this.block_public_acls == true && aws_s3_bucket_public_access_block.this.restrict_public_buckets == true
    error_message = "Public access must be blocked."
  }
}

run "versioning_enabled" {
  command = plan
  assert {
    condition     = aws_s3_bucket_versioning.this.versioning_configuration[0].status == "Enabled"
    error_message = "Versioning must be enabled."
  }
}
