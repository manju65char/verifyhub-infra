# Purpose: values people and tools read after a plan or apply.
output "cluster_name" {
  value = module.eks.cluster_name
}

output "vpc_id" {
  value = module.network.vpc_id
}

output "jobs_queue_url" {
  value = module.queue.queue_url
}

output "documents_bucket" {
  value = module.documents.bucket_name
}

output "loki_bucket" {
  value = module.loki_bucket.bucket_name
}

output "postgres_endpoint" {
  value = module.postgres.endpoint
}

output "certificate_arn" {
  value = module.edge.certificate_arn
}

output "web_acl_arn" {
  value = module.edge.web_acl_arn
}

output "alerts_topic_arn" {
  value = module.observability.alerts_topic_arn
}
