# Purpose: inputs for the EKS cluster, its system node group, and its add-ons.
variable "name" {
  type = string
}

variable "kubernetes_version" {
  type    = string
  default = "1.31"
}

variable "subnet_ids" {
  type = list(string)
}

variable "secrets_kms_arn" {
  type = string
}

variable "admin_role_arn" {
  type        = string
  default     = ""
  description = "Role that gets cluster admin for first bootstrap. Empty means none."
}

variable "system_instance_types" {
  type    = list(string)
  default = ["m6i.large"]
}

variable "tags" {
  type    = map(string)
  default = {}
}
