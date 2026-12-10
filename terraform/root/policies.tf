# Purpose: least-privilege permissions per workload. Each document lists only what that
# workload needs, scoped to named resources.

# API: sends jobs to the queue. Upload URLs come from the Document Service inside the cluster.
data "aws_iam_policy_document" "api" {
  statement {
    sid       = "SendJobs"
    actions   = ["sqs:SendMessage", "sqs:GetQueueAttributes"]
    resources = [module.queue.queue_arn]
  }
  statement {
    sid       = "EncryptJobs"
    actions   = ["kms:GenerateDataKey", "kms:Decrypt"]
    resources = [module.kms.arns["queue"]]
  }
}

# Worker: receives jobs, reads documents under one prefix, decrypts with two keys.
# It writes results to RDS through its database user, which the database module governs.
data "aws_iam_policy_document" "worker" {
  statement {
    sid       = "ConsumeJobs"
    actions   = ["sqs:ReceiveMessage", "sqs:DeleteMessage", "sqs:ChangeMessageVisibility", "sqs:GetQueueAttributes"]
    resources = [module.queue.queue_arn]
  }
  statement {
    sid       = "DecryptJobs"
    actions   = ["kms:Decrypt"]
    resources = [module.kms.arns["queue"]]
  }
  statement {
    sid       = "ReadDocumentsOnly"
    actions   = ["s3:GetObject"]
    resources = ["${module.documents.bucket_arn}/documents/*"]
  }
  statement {
    sid       = "DecryptDocuments"
    actions   = ["kms:Decrypt"]
    resources = [module.kms.arns["documents"]]
  }
}

# Document Service: creates presigned URLs. A presigned URL carries the signer's permissions,
# so this role holds exactly what the URL allows: one prefix and the documents key.
data "aws_iam_policy_document" "document" {
  statement {
    sid       = "PresignPutGetDocuments"
    actions   = ["s3:PutObject", "s3:GetObject"]
    resources = ["${module.documents.bucket_arn}/documents/*"]
  }
  statement {
    sid       = "UseDocumentsKey"
    actions   = ["kms:GenerateDataKey", "kms:Decrypt"]
    resources = [module.kms.arns["documents"]]
  }
}

# KEDA operator: reads queue depth only
data "aws_iam_policy_document" "keda" {
  statement {
    sid       = "ReadQueueDepth"
    actions   = ["sqs:GetQueueAttributes"]
    resources = [module.queue.queue_arn]
  }
}

# EBS CSI driver: creates and attaches volumes for Prometheus.
# Known gap: broader than the official policy, which adds tag conditions. Tighten in a next pass.
data "aws_iam_policy_document" "ebs_csi" {
  statement {
    sid = "VolumeLifecycle"
    actions = [
      "ec2:CreateVolume", "ec2:AttachVolume", "ec2:DetachVolume", "ec2:DeleteVolume",
      "ec2:ModifyVolume", "ec2:CreateSnapshot", "ec2:DeleteSnapshot",
      "ec2:CreateTags", "ec2:DeleteTags", "ec2:DescribeAvailabilityZones",
      "ec2:DescribeInstances", "ec2:DescribeSnapshots", "ec2:DescribeTags",
      "ec2:DescribeVolumes", "ec2:DescribeVolumesModifications",
    ]
    resources = ["*"]
  }
}
