#!/usr/bin/env bash
# Usage: ./scripts/destroy.sh <dev|uat|prod>   (cost control: tear an env down)
set -euo pipefail
ENV="${1:?env required}"
cd "$(dirname "$0")/../envs/$ENV"
terraform destroy -input=false -var-file=terraform.tfvars
