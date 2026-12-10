# Decisions

## Summary
VerifyHub is a KYC platform on AWS. One Terraform root with per-environment tfvars builds the AWS layer.
Argo CD deploys cluster contents from Git. Traffic enters through a WAF-protected public ALB, then the public
NGINX controller, then the services. Admin Console sits behind a separate internal ALB and a second NGINX
controller, with OIDC login. Prometheus, Grafana, and Alertmanager measure and alert on SLOs. Each workload
that calls AWS has its own IAM role, linked through EKS Pod Identity.

## Key decisions (choice, alternative, reason, cost, revisit when)

1. **EKS over ECS Fargate.** The JD asks for Kubernetes, and KEDA scales the Worker on SQS depth.
   Cost: cluster upgrades and platform surface. Revisit when no service needs queue-based scaling.

2. **One Terraform root with per-environment tfvars.** One code path, so environments cannot drift.
   Cost: one plan covers everything, so blast radius is larger. Revisit when teams need separate state.

3. **Terraform owns AWS, Argo CD owns the cluster.** The Terraform Helm provider needs a reachable cluster
   at plan time, which breaks an offline plan. Cost: two change flows.

4. **NGINX behind an ALB.** SLOs use ingress-nginx metrics. The ALB keeps TLS and WAF at the edge.
   Cost: one more hop, and two controllers.

5. **Two NGINX controllers.** Admin traffic never shares a controller with public traffic.

6. **Docker Hub images with explicit tags.** The assignment provides Docker Hub. Images are referenced
   but not pushed for this submission. The CI images job builds them only to scan. Cost: tags are mutable.
   Digest pinning and signing are next steps.

7. **Five services, one chart, one ApplicationSet.** One template, one list entry per service.

8. **Least privilege per workload.** API sends jobs. Worker receives jobs, reads one document prefix, and writes
   results. Document Service creates presigned URLs. KEDA reads queue depth with its own role. Dashboard and
   Admin Console have no AWS permissions.

9. **Document Service is cluster-internal.** Clients upload straight to S3 with presigned URLs, so large files
   never pass through the API.

10. **SQS over RabbitMQ.** Managed, KEDA-native, DLQ and redrive built in. Delivery is at least once, so the
    Worker must be idempotent.

11. **RDS PostgreSQL Multi-AZ for verification records.** Documents go to S3. DocumentDB and Redis are next steps.

12. **KMS keys per data class, with key policies.** A role that can read logs cannot read documents.

13. **30-day Prometheus retention.** The 28-day error budget needs at least 28 days of data.

14. **Error ratio excludes 4xx.** A 4xx is usually a client mistake. Cost: a flood of bad requests is invisible
    to the SLO. Track 429 separately as a next step.

15. **Burn-rate alerts.** Page at 14.4x over 1 hour (confirmed at 5 minutes), which spends 2% of the 30-day budget.
    Ticket at 6x over 6 hours (confirmed at 30 minutes), which spends 5%.

16. **Uptime probes inside the cluster.** They show the endpoints answer. They do not show what customers see.

17. **Offline validation.** The offline plan proves the configuration matches the provider schema. It does not
    prove AWS accepts every value, or that IAM evaluates as intended. The root's backend block is removed in the copy only.

18. **Deletion protection and prevent_destroy on stateful resources.** These block dev teardown on purpose.
    Remove them in a documented change, never by hand.

## Assumptions (confirm with the client and developers)
- Baseline 500 verifications per hour, peak 5,000 per hour.
- Each service is a Python package started with `python -m <module>`, on port 8080, with /healthz and /readyz.
- Metrics come from ingress-nginx, so alerts do not depend on application code.
- The Worker has no HTTP port.
- Document retention is 30 days in dev and staging. The client sets the production policy.
- Region ap-south-1 for data residency, ap-south-2 for disaster recovery. RBI and client rules to be confirmed.
- Customers use API keys. No third-party identity provider is in scope for the API.

## Known gaps
- Nothing has been applied to AWS or a cluster.
- Offline plans pass for dev, staging, and prod. No real plan has been run against AWS.
- Offline plans do not prove that AWS accepts each value or evaluates IAM policies.
- promtool, the Trivy scan, and the runbook link check are defined in CI and have not yet been run.
- The ALB Ingress files contain REPLACE_* placeholders for the certificate and WAF ARNs.
- The health check uses port 10254 on the NGINX pods. This is the most likely first-run problem.
- The alb-oidc-secret for Admin Console login does not exist. External Secrets is a next step.
- Alertmanager receivers (PagerDuty, Slack) are not configured.
- Grafana is reached by port-forward, not through an SSO-protected ALB.
- Loki is not deployed. Its S3 bucket is provisioned.
- The EBS CSI policy is broader than the official one. It will be tightened to the official tag conditions.
- Karpenter, DocumentDB, Redis, and the Video KYC worker are next steps.
- Staging and prod values files for the services are not written. Only Terraform tfvars exist for those environments.
- RTO (1 hour) and RPO (5 minutes) are targets, not tested values.
- Checkov runs in soft-fail mode. Findings are recorded in docs/validation-log.md.

## Next steps
- Staging and prod values for all five services.
- External Secrets Operator for the OIDC secret and alert receivers.
- SSO-protected access for Grafana, and the Loki chart.
- Karpenter with spot capacity for the Worker.
- DocumentDB and Redis modules.
- Digest pinning and image signing.
- Network Firewall with a domain allowlist.
- External synthetic checks from several regions.
- Measured DR drills to validate the RTO and RPO targets.

Out of scope: Video KYC worker and ClickHouse MIS reporting.