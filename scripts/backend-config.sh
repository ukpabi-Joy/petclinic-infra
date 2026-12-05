#!/usr/bin/env bash
# Writes backend.hcl for a stack, using the CLI's current AWS account.
set -euo pipefail

STACK="${1:?usage: backend-config.sh <stack-name>}"
ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
REGION="${AWS_REGION:-$(aws configure get region)}"

cat > backend.hcl <<EOT
bucket       = "petclinic-tfstate-${ACCOUNT_ID}"
key          = "${STACK}/terraform.tfstate"
region       = "${REGION}"
encrypt      = true
use_lockfile = true
EOT

echo "Wrote backend.hcl for stack '${STACK}' in account ${ACCOUNT_ID}"
