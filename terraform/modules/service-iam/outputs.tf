# Purpose: the role ARN, for review.
output "role_arn" {
  value = aws_iam_role.this.arn
}
