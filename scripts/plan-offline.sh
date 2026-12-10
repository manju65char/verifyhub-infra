#!/usr/bin/env bash
# Purpose: produce a plan with no AWS account.
# Copies the root and modules into build/, swaps in a provider with dummy credentials,
# and plans the copy. The real files are never edited.
# Proves: the configuration matches the AWS provider schema.
# Does not prove: AWS accepts every value, or IAM policies evaluate as intended.
set -euo pipefail
cd "$(cd "$(dirname "$0")/.." && pwd)"

ENV="${1:-dev}"
WORK="build/offline/root"
VARS="$PWD/terraform/envs/${ENV}.tfvars"

rm -rf build/offline && mkdir -p build/offline
cp -R terraform/root "$WORK"
cp -R terraform/modules build/offline/modules

cat > "$WORK/providers.tf" <<'PROV'
provider "aws" {
  region                      = var.region
  access_key                  = "offline"
  secret_key                  = "offline"
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_metadata_api_check     = true
  skip_region_validation      = true

  default_tags {
    tags = local.tags
  }
}
PROV

export AWS_SHARED_CREDENTIALS_FILE=/dev/null AWS_CONFIG_FILE=/dev/null
unset AWS_PROFILE AWS_SESSION_TOKEN
export AWS_ACCESS_KEY_ID=offline AWS_SECRET_ACCESS_KEY=offline AWS_REGION=ap-south-1

terraform -chdir="$WORK" init -backend=false -input=false -no-color

set +e
terraform -chdir="$WORK" plan -input=false -no-color -refresh=false -lock=false \
  -var-file="$VARS" > "build/plan-${ENV}.txt" 2>&1
rc=$?
set -e

tail -n 40 "build/plan-${ENV}.txt"
echo "Full plan: build/plan-${ENV}.txt. Exit code: ${rc}"
exit "$rc"
