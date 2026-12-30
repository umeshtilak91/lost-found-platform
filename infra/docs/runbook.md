# Infra pipeline runbook

## Repos & roles
- This repo (`lost-found-infra`) holds all Terraform.
- GitHub assumes AWS via OIDC — no stored keys:
  - `TF_PLAN_ROLE_ARN`  — read-only, used on pull requests.
  - `TF_APPLY_ROLE_ARN` — write, used only on pushes to `main`.
- State: S3 `lost-found-tfstate-ACCOUNT_ID` + DynamoDB lock `lost-found-tflock`.

## One-time setup
1. `cd global/backend && terraform init && terraform apply`   # state bucket + lock
2. `cd global/iam && terraform init && terraform apply`       # OIDC provider + CI roles
   - copy outputs `TF_PLAN_ROLE_ARN`, `TF_APPLY_ROLE_ARN`.
3. In GitHub repo settings:
   - Secrets: `TF_PLAN_ROLE_ARN`, `TF_APPLY_ROLE_ARN`, `INFRACOST_API_KEY`.
   - Environments: create `dev`, `uat`, `prod`; add **required reviewers** to `prod`.
   - Branch protection on `main`: require PR + the `validate` and `plan` checks.

## Day-to-day
- Change infra → open a PR.
- CI runs `fmt`, `tflint`, `checkov`, then `plan` for dev/uat/prod and
  comments the plan + cost on the PR.
- A reviewer approves → merge to `main`.
- `apply` runs dev → uat → prod in order; **prod pauses for a reviewer**.

## Rollback
- Revert the PR and merge → `apply` returns infra to the previous definition.
- Terraform state history is versioned in S3 (object versioning on).

## Emergency / local
- Only for break-glass: assume the apply role locally and run
  `./scripts/plan.sh <env>` then `./scripts/apply.sh <env>`.
- Never commit `*.tfstate` or `*.tfvars.secret` (see .gitignore).

## Cost control
- `./scripts/destroy.sh dev` tears an env down.
- Prefer one shared cluster (3 namespaces) over 3 clusters for learning.
