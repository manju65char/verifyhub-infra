# Purpose: inputs for the jobs queue and its dead-letter queue.
variable "name" {
  type = string
}

variable "kms_key_arn" {
  type = string
}

variable "visibility_timeout" {
  type    = number
  default = 300
}

variable "max_receive_count" {
  type    = number
  default = 5
}

variable "tags" {
  type    = map(string)
  default = {}
}
