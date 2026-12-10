# Purpose: inputs for a set of customer-managed KMS keys, one per data class.
variable "prefix" {
  type = string
}

variable "account_id" {
  type = string
}

variable "keys" {
  type        = map(string)
  description = "Logical key name mapped to its purpose"
}

variable "service_access" {
  type        = map(list(string))
  default     = {}
  description = "Key name mapped to AWS service principals allowed to use it"
}
