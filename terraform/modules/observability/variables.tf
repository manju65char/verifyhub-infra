# Purpose: inputs for the CloudWatch alarms on AWS-managed resources.
variable "prefix" {
  type = string
}

variable "queue_name" {
  type = string
}

variable "dlq_name" {
  type = string
}

variable "db_identifier" {
  type = string
}

variable "kms_key_arn" {
  type = string
}

variable "queue_age_threshold_s" {
  type    = number
  default = 300
}

variable "tags" {
  type    = map(string)
  default = {}
}
