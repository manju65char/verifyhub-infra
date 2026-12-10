#!/usr/bin/env bash
# Purpose: run every check that needs no AWS credentials.
set -euo pipefail
cd "$(cd "$(dirname "$0")/.." && pwd)"

echo "==> 1. Format check"
terraform fmt -check -recursive terraform

echo "==> 2. Root: init without backend, then validate"
terraform -chdir=terraform/root init -backend=false -input=false -no-color
terraform -chdir=terraform/root validate -no-color

echo "==> 3. Modules: validate each, and run tests where a tests folder exists"
for m in terraform/modules/*/; do
  echo "--- ${m}"
  terraform -chdir="$m" init -backend=false -input=false -no-color >/dev/null
  terraform -chdir="$m" validate -no-color
  if [ -d "${m}tests" ]; then
    terraform -chdir="$m" test -no-color
  fi
done

echo "==> 4. TFLint"
if command -v tflint >/dev/null 2>&1; then
  tflint --init
  tflint --recursive terraform
else
  echo "tflint not installed: SKIPPED"
fi

echo "==> 5. Checkov (soft fail: record every finding in docs/validation-log.md)"
if command -v checkov >/dev/null 2>&1; then
  checkov -d terraform --framework terraform --quiet --compact --soft-fail
else
  echo "checkov not installed: SKIPPED"
fi

echo "==> validate.sh finished"
