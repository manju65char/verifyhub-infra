# Requirements traceability

| Assignment requirement | Where it is met |
|---|---|
| One product, many environments | terraform/root (one root), terraform/envs/*.tfvars, allowed_account_ids in providers.tf |
| Cheap new environment or region | Add a tfvars file. Region and CIDRs are variables. |
| Changes stay localized and reviewable | Modules with explicit inputs (terraform/modules). Plan per environment in deploy.yml. |
| Right packaging and orchestration | EKS (modules/eks). HPA for API, Dashboard, Document Service. KEDA on SQS for the Worker. |
| Git-driven, auditable change | ci.yml on every pull request. deploy.yml with environment approval. Argo CD (platform/argocd). |
| Rollback | Tags in platform/values/dev. Git revert. prevent_destroy on stateful resources. |
| Only what must be exposed is exposed | Public ALB on 443 with WAF (modules/edge). Private app and data subnets. Data tier has no default route. Admin on an internal ALB with OIDC. Document Service is cluster-internal. |
| Identity and access | service-iam per workload via Pod Identity. Scoped documents in terraform/root/policies.tf. |
| Secrets | RDS master password managed by RDS in Secrets Manager. OIDC secret and alert receivers are next steps. |
| Encryption | kms module: one key per data class, with key policies. TLS-only bucket policy. Encrypted RDS, SQS, EBS. |
| Container supply chain | Non-root images (services/*/Dockerfile). Restricted pod security (charts/service, platform/policies). Trivy scan (ci.yml). |
| SLOs and error budget | platform/observability/rules/vh-slo-and-symptoms.yaml. 28-day budget panel in dashboards/api-overview.yaml. |
| Alerts with runbooks | Every alert has runbook_url. Files in docs/runbooks. CI checks links resolve. |
| Dashboards | platform/observability/dashboards/api-overview.yaml |
| Diagrams with source | docs/diagrams/*.mmd, rendered to *.svg |
| Validation | scripts/validate.sh, scripts/plan-offline.sh, tests/observability, docs/validation-log.md |
