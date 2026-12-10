# Purpose: compose the modules. Each module receives only its inputs. Nothing is hardcoded here.

# Encryption keys, one per data class, so a role that reads logs cannot read documents.
module "kms" {
  source     = "../modules/kms"
  prefix     = local.prefix
  account_id = var.account_id
  keys = {
    documents = "S3 documents (PII)"
    database  = "RDS PostgreSQL"
    queue     = "SQS jobs queue"
    logs      = "Flow logs, CloudWatch, SNS alarms"
    secrets   = "EKS secrets"
  }
  service_access = {
    logs = ["logs.${var.region}.amazonaws.com", "sns.amazonaws.com", "cloudwatch.amazonaws.com"]
  }
}

# Network: three tiers across three AZs
module "network" {
  region           = var.region
  source           = "../modules/network"
  name             = local.prefix
  cluster_name     = local.cluster
  vpc_cidr         = var.vpc_cidr
  azs              = var.azs
  nat_per_az       = var.nat_per_az
  flow_log_kms_arn = module.kms.arns["logs"]
  tags             = local.tags
}

# Cluster: EKS with a three-node system group
module "eks" {
  source             = "../modules/eks"
  name               = local.cluster
  kubernetes_version = var.kubernetes_version
  subnet_ids         = module.network.app_subnet_ids
  secrets_kms_arn    = module.kms.arns["secrets"]
  admin_role_arn     = var.admin_role_arn
  tags               = local.tags
}

# Jobs queue with dead-letter queue
module "queue" {
  source             = "../modules/queue"
  name               = "${local.prefix}-verification-jobs"
  kms_key_arn        = module.kms.arns["queue"]
  visibility_timeout = var.visibility_timeout
  tags               = local.tags
}

# Document bucket for ID documents and selfies (PII)
module "documents" {
  source         = "../modules/storage"
  bucket_name    = "${local.prefix}-documents-${var.account_id}"
  kms_key_arn    = module.kms.arns["documents"]
  retention_days = var.document_retention_days
  tags           = local.tags
}

# Bucket reserved for Loki log chunks (Loki itself is a next step)
module "loki_bucket" {
  source         = "../modules/storage"
  bucket_name    = "${local.prefix}-loki-${var.account_id}"
  kms_key_arn    = module.kms.arns["logs"]
  retention_days = 30
  tags           = local.tags
}

# Relational data: verification records and results
module "postgres" {
  source         = "../modules/database-postgres"
  name           = "${local.prefix}-pg"
  vpc_id         = module.network.vpc_id
  subnet_ids     = module.network.data_subnet_ids
  allowed_sg_ids = [module.eks.cluster_security_group_id]
  kms_key_arn    = module.kms.arns["database"]
  instance_class = var.pg_instance_class
  tags           = local.tags
}

# Certificate for the public and admin hostnames, and the WAF in front of the public ALB
module "edge" {
  source      = "../modules/edge"
  name        = local.prefix
  domain_name = var.domain_name
  zone_id     = var.zone_id
  rate_limit  = var.waf_rate_limit
  tags        = local.tags
}

# One IAM role per workload that calls AWS. Dashboard and Admin Console have none, by design.
module "iam_api" {
  source       = "../modules/service-iam"
  cluster_name = module.eks.cluster_name
  service      = "verifyhub-api"
  policy_json  = data.aws_iam_policy_document.api.json
  tags         = local.tags
}

module "iam_worker" {
  source       = "../modules/service-iam"
  cluster_name = module.eks.cluster_name
  service      = "verifyhub-worker"
  policy_json  = data.aws_iam_policy_document.worker.json
  tags         = local.tags
}

module "iam_document" {
  source       = "../modules/service-iam"
  cluster_name = module.eks.cluster_name
  service      = "verifyhub-document"
  policy_json  = data.aws_iam_policy_document.document.json
  tags         = local.tags
}

# KEDA reads queue depth with its own role, so the Worker never needs that permission
module "iam_keda" {
  source       = "../modules/service-iam"
  cluster_name = module.eks.cluster_name
  service      = "keda-operator"
  namespace    = "keda"
  policy_json  = data.aws_iam_policy_document.keda.json
  tags         = local.tags
}

# Prometheus persistent volumes need the EBS CSI driver, which needs this role
module "iam_ebs_csi" {
  source       = "../modules/service-iam"
  cluster_name = module.eks.cluster_name
  service      = "ebs-csi-controller-sa"
  namespace    = "kube-system"
  policy_json  = data.aws_iam_policy_document.ebs_csi.json
  tags         = local.tags
}

# AWS Load Balancer Controller creates the ALBs from Ingress objects.
# Its policy is the official file downloaded in Batch 1, committed unchanged.
module "iam_lbc" {
  source       = "../modules/service-iam"
  cluster_name = module.eks.cluster_name
  service      = "aws-load-balancer-controller"
  namespace    = "kube-system"
  policy_json  = file("${path.module}/policies/aws-lbc-iam-policy.json")
  tags         = local.tags
}

# Alarms for SQS, RDS, and the alerts topic
module "observability" {
  source                = "../modules/observability"
  prefix                = local.prefix
  queue_name            = module.queue.queue_name
  dlq_name              = module.queue.dlq_name
  db_identifier         = module.postgres.identifier
  kms_key_arn           = module.kms.arns["logs"]
  queue_age_threshold_s = var.queue_age_threshold_s
  tags                  = local.tags
}
