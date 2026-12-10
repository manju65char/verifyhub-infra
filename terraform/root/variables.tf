# Purpose: every input that differs between environments. Values live in terraform/envs/*.tfvars.

variable "environment" {
  type = string
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be dev, staging, or prod."
  }
}

variable "account_id" {
  type = string
  validation {
    condition     = can(regex("^[0-9]{12}$", var.account_id))
    error_message = "account_id must be a 12-digit AWS account ID."
  }
}

variable "region" {
  type    = string
  default = "ap-south-1"
}

variable "vpc_cidr" {
  type = string
}

variable "azs" {
  type = list(string)
  validation {
    condition     = length(var.azs) == 3
    error_message = "Exactly three availability zones are required."
  }
}

variable "nat_per_az" {
  type        = bool
  default     = false
  description = "true gives one NAT per AZ (production); false gives one NAT (dev)"
}

variable "cost_center" {
  type = string
}

variable "kubernetes_version" {
  type    = string
  default = "1.31"
}

variable "admin_role_arn" {
  type        = string
  default     = ""
  description = "IAM role that gets cluster admin for bootstrap. Empty means none."
}

variable "visibility_timeout" {
  type        = number
  default     = 300
  description = "Seconds a job stays hidden while a Worker processes it"
}

variable "document_retention_days" {
  type    = number
  default = 30
}

variable "pg_instance_class" {
  type    = string
  default = "db.t4g.medium"
}

variable "waf_rate_limit" {
  type        = number
  default     = 2000
  description = "Requests per 5 minutes per client IP"
}

variable "queue_age_threshold_s" {
  type    = number
  default = 300
}

variable "domain_name" {
  type        = string
  description = "Base domain for this environment, for example dev.verifyhub.example.com"
}

variable "zone_id" {
  type        = string
  description = "Route 53 hosted zone ID that contains domain_name"
}

locals {
  prefix  = "vh-${var.environment}"
  cluster = "${local.prefix}-eks"
  tags = {
    env         = var.environment
    service     = "verifyhub"
    owner       = "platform"
    cost-center = var.cost_center
    data-class  = "pii"
    managed-by  = "terraform"
  }
}
