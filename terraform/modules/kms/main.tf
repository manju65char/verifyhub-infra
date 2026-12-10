# Purpose: one customer-managed key per data class, each with a key policy.
# The account root keeps control, so IAM policies can grant use of the key.
# Named AWS services get only the actions they need on that one key.

data "aws_iam_policy_document" "key" {
  for_each = var.keys

  statement {
    sid       = "AccountRootFullControl"
    actions   = ["kms:*"]
    resources = ["*"]
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${var.account_id}:root"]
    }
  }

  dynamic "statement" {
    for_each = toset(lookup(var.service_access, each.key, []))
    content {
      sid       = "Svc${replace(replace(statement.value, ".", ""), "-", "")}"
      actions   = ["kms:Encrypt", "kms:Decrypt", "kms:ReEncrypt*", "kms:GenerateDataKey*", "kms:DescribeKey"]
      resources = ["*"]
      principals {
        type        = "Service"
        identifiers = [statement.value]
      }
    }
  }
}

resource "aws_kms_key" "this" {
  for_each                = var.keys
  description             = "${var.prefix} ${each.value}"
  enable_key_rotation     = true
  deletion_window_in_days = 30
  policy                  = data.aws_iam_policy_document.key[each.key].json
}

resource "aws_kms_alias" "this" {
  for_each      = var.keys
  name          = "alias/${var.prefix}-${each.key}"
  target_key_id = aws_kms_key.this[each.key].key_id
}
