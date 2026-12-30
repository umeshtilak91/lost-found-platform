# AWS EKS deployment (infra + app pipelines)

Two pipelines, kept separate (see diagrams below).

## Infra pipeline  (`infra/`, Terraform)
- Builds VPC, EKS (k8s 1.32), RDS Postgres 16, ECR, S3, IAM/OIDC.
- State in S3 + DynamoDB lock. One state per env (dev/uat/prod).
- GitHub Actions `infra/.github/workflows/terraform.yml`:
  fmt → tflint → checkov → plan (PR comment) → apply (dev→uat→prod, prod gated).
- Roles assumed via OIDC (no stored keys): `TF_PLAN_ROLE_ARN`, `TF_APPLY_ROLE_ARN`.

## App pipeline  (`.github/workflows/`, `deploy/helm`, `gitops/`)
1. `ci.yml` — test, scan, build, push `lost-found-api/web:<sha>` to ECR.
2. `deploy.yml` — bump `gitops/envs/dev/values.yaml` with the new tag.
3. ArgoCD (in cluster) watches `gitops/`, deploys: migrate job → rolling update.
4. Promote dev→uat→prod by PRs changing `gitops/envs/<env>/values.yaml`
   (prod requires a reviewer).

## First-time setup
See `infra/docs/runbook.md`. Summary:
1. `infra/global/backend` apply  → state bucket + lock.
2. `infra/global/iam` apply       → OIDC + CI roles (copy role ARNs).
3. `infra/envs/dev` apply         → cluster + db + ecr.
4. Install ArgoCD + add-ons from `gitops/platform/`.
5. Set GitHub repo variables/secrets, then push to `main`.

## Environments
dev (auto) → uat (PR) → prod (PR + required reviewer).

NOTE: `ACCOUNT_ID`, `CHANGE_ME` and `*_ARN` placeholders in `infra/` must be
filled with your own values. Never commit real state files or credentials.
