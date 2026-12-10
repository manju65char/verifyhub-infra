# Purpose: certificate and WAF ARNs. These go into the ALB Ingress annotations.
output "certificate_arn" {
  value = aws_acm_certificate_validation.this.certificate_arn
}

output "web_acl_arn" {
  value = aws_wafv2_web_acl.this.arn
}
