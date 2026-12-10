# Purpose: one role per workload. The service name must equal the Helm release name,
# because that is how the Kubernetes ServiceAccount is linked to this role.
variable "cluster_name" {
  type = string
}

variable "service" {
  type        = string
  description = "Helm release name and ServiceAccount name"
}

variable "namespace" {
  type    = string
  default = "verifyhub"
}

variable "policy_json" {
  type        = string
  description = "Inline policy for this one workload"
}

variable "tags" {
  type    = map(string)
  default = {}
}
