# Validation log

Paste real output for each check. Record each failure and its fix. Do not mark a check as passed unless it passed.

| Check | Command | Result |
|---|---|---|
| Module validate (15 modules) | terraform validate per module | PASS |
| Module tests | terraform test in queue and storage | PASS: queue 3/3, storage 2/2 |
| Network region fix | removed aws_region data source, took region from root | PASS after fix |
| Root validate | terraform validate in terraform/root | Record result |
| Offline plan (dev) | bash scripts/plan-offline.sh dev | PASS: 113 to add, 0 to change, 0 to destroy |
| Helm render (5 dev values) | helm template per service | PASS |
| Helm lint (api-gateway) | helm lint | PASS (one info line about chart icon) |
| gitleaks | gitleaks detect --source . | Record result |
| tflint | tflint --recursive terraform | Record result |
| Checkov | checkov -d terraform | Record findings count and accepted reasons |
| promtool check and test | Docker, or CI | Pending in CI |
| Trivy image scan | CI images job | Pending in CI |
| Runbook link check | CI platform job | Pending in CI |
| Staging and prod offline plans | bash scripts/plan-offline.sh staging, prod | Not run |

## Known issues found during the build
- Network module used an AWS data source for the region. Replaced by a root variable.
- DB ingress rule used for_each on an unknown value. Replaced by count.
- Offline plan copies the root and replaces versions.tf, so the backend block is removed in the copy only.
