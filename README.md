# VerifyHub Infrastructure

Infrastructure as code for the VerifyHub KYC verification platform on AWS.
Terraform owns the AWS resources. Argo CD owns what runs in the EKS cluster, from Git.

## Status
Designed and validated locally. Not applied to any AWS account or cluster.
See docs/validation-log.md for real results and DECISIONS.md for known gaps.

## Where to start
1. DECISIONS.md: reasoning, tradeoffs, and known gaps.
2. docs/requirements-traceability.md: each assignment requirement and the file that meets it.
3. docs/diagrams/: system layout, verification flow (upload to result), CI/CD, observability (SVG and source).
4. docs/validation-log.md: the output of every check.

## Repository map
| Path | What it holds |
|---|---|
| terraform/root | The one Terraform root used by every environment |
| terraform/envs | One tfvars file per environment (dev, staging, prod) |
| terraform/modules | Reusable modules with no environment values inside |
| platform/argocd | Argo CD root app and child apps with sync waves |
| platform/charts/service | One Helm chart used by all five services |
| platform/values/dev | One values file per service |
| platform/edge | Public and internal ALB Ingress objects |
| platform/observability | Alert rules, uptime probes, dashboard |
| platform/policies | Namespace, NetworkPolicies, StorageClass |
| services | One Dockerfile per service. app/ is the provided stub, unchanged |
| tests/observability | promtool tests for the alert rules |
| scripts | validate.sh and plan-offline.sh |
| docs | Runbooks, diagrams, app contract, validation log |

## Prerequisites (Windows, Git Bash)
- Git, Terraform 1.10 or later, TFLint, gitleaks.
- Helm 3 (optional locally; CI also runs it).
- Checkov, in a virtual environment outside the repo (optional locally).
- Docker and yq (optional locally; CI runs the promtool and image checks).

Run every command from the repo root.

## 1. Validate (no AWS credentials)
    bash scripts/validate.sh

## 2. Offline plan (no AWS credentials)
    bash scripts/plan-offline.sh dev

Copies the code to build/, uses dummy credentials, removes the backend in the copy, and makes no AWS calls.
Full output goes to build/plan-dev.txt.

## 3. Alert-rule tests (CI, or locally with yq and Docker)
    mkdir -p build/rules
    yq '{"groups": .spec.groups}' platform/observability/rules/vh-slo-and-symptoms.yaml > build/rules/vh-slo-and-symptoms.yaml
    docker run --rm -v "$PWD:/w" -w /w --entrypoint promtool prom/prometheus:v2.54.1 check rules build/rules/vh-slo-and-symptoms.yaml
    docker run --rm -v "$PWD:/w" -w /w --entrypoint promtool prom/prometheus:v2.54.1 test rules tests/observability/alerts.test.yaml

## 4. Real deployment (described, not run)
1. Create the state bucket and KMS key once, in the shared account. Create the GitHub OIDC roles for plan and apply.
2. Run deploy.yml for dev. The plan is shown at the environment gate, and applied only after approval.
3. Connect to the cluster and install Argo CD once.
4. Apply platform/argocd/root-app.yaml. Argo CD syncs waves 1 to 3.
5. Fill the REPLACE_* values in platform/edge from the Terraform outputs, and commit through a pull request.

## 5. Observability
- Status and latency: ingress-nginx metrics, scraped by Prometheus.
- Uptime: Probe resources, through the blackbox exporter, from inside the cluster.
- Error budget: 28-day panel on the dashboard vh-api-overview.
- Alerts: burn-rate pages and tickets, plus symptom alerts. Each links to a runbook.
