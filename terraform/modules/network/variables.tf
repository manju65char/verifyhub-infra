# Purpose: inputs for the VPC. Subnet CIDRs are derived from vpc_cidr, never typed by hand.
variable "name" {
  type = string
}

variable "cluster_name" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "azs" {
  type = list(string)
}

variable "nat_per_az" {
  type        = bool
  default     = false
  description = "true gives one NAT per AZ (production); false gives one NAT (dev)"
}

variable "flow_log_kms_arn" {
  type    = string
  default = null
}

variable "interface_endpoints" {
  type        = list(string)
  default     = ["sqs", "sts", "secretsmanager", "kms", "logs", "ssm", "ssmmessages", "ec2messages"]
  description = "Interface endpoints so AWS API traffic stays on the AWS network"
}

variable "tags" {
  type    = map(string)
  default = {}
}

# Region comes from the root, so no AWS data source is needed to build endpoint names.
variable "region" {
  type = string
}
