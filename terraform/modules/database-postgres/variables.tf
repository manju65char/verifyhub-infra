# Purpose: inputs for the PostgreSQL database that holds verification records.
variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "allowed_sg_ids" {
  type        = list(string)
  description = "Security groups allowed to reach the database port"
}

variable "kms_key_arn" {
  type = string
}

variable "instance_class" {
  type    = string
  default = "db.t4g.medium"
}

variable "allocated_storage" {
  type    = number
  default = 100
}

variable "max_allocated_storage" {
  type    = number
  default = 500
}

variable "backup_retention_days" {
  type    = number
  default = 14
}

variable "db_name" {
  type    = string
  default = "verifyhub"
}

variable "master_username" {
  type    = string
  default = "vhadmin"
}

variable "tags" {
  type    = map(string)
  default = {}
}
