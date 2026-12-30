#!/usr/bin/env bash
# Usage: ./scripts/plan.sh <dev|uat|prod>
set -euo pipefail
ENV="${1:?env required}"
cd "$(dirname "$0")/../envs/$ENV"
terraform init -input=false
terraform plan -input=false -var-file=terraform.tfvars -out=plan.tfplan
