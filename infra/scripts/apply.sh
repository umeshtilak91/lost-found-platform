#!/usr/bin/env bash
# Usage: ./scripts/apply.sh <dev|uat|prod>   (runs the reviewed plan)
set -euo pipefail
ENV="${1:?env required}"
cd "$(dirname "$0")/../envs/$ENV"
terraform apply -input=false plan.tfplan
