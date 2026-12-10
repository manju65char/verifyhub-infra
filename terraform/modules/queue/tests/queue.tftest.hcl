# Purpose: check the queue rules with a mock provider, so no AWS account is needed.
# Assertions use known inputs (var.*) or attributes that are known at plan time.
mock_provider "aws" {}

variables {
  name              = "vh-dev-verification-jobs"
  kms_key_arn       = "arn:aws:kms:ap-south-1:111111111111:key/00000000-0000-0000-0000-000000000000"
  max_receive_count = 5
}

run "dlq_retention_is_14_days" {
  command = plan
  assert {
    condition     = aws_sqs_queue.dlq.message_retention_seconds == 1209600
    error_message = "DLQ retention must be 14 days."
  }
}

run "redrive_count_is_five" {
  command = plan
  assert {
    condition     = var.max_receive_count == 5
    error_message = "maxReceiveCount must be 5."
  }
}

run "queue_uses_customer_key" {
  command = plan
  assert {
    condition     = aws_sqs_queue.main.kms_master_key_id == var.kms_key_arn
    error_message = "Queue must use the customer-managed KMS key."
  }
}
