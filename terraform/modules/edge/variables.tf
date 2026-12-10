# Purpose: inputs for the certificate and the WAF in front of the public ALB.
variable "name" {
  type = string
}

variable "domain_name" {
  type = string
}

variable "zone_id" {
  type = string
}

variable "rate_limit" {
  type        = number
  default     = 2000
  description = "Requests per 5 minutes per client IP"
}

variable "tags" {
  type    = map(string)
  default = {}
}
