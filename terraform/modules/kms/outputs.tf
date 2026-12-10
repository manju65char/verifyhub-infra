# Purpose: key ARNs by logical name, so other modules can reference a key without hardcoding it.
output "arns" {
  value = { for k, v in aws_kms_key.this : k => v.arn }
}
