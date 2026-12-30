# Lost & Found — Infrastructure (Terraform)

Builds the AWS resources for the Lost & Found platform: VPC, EKS, RDS Postgres,
ECR, S3, and the GitHub OIDC role CI uses to push images. One isolated state per
environment (dev / uat / prod).

## Layout
- `modules/`  reusable building blocks (vpc, eks, rds, ecr, s3, iam-github-oidc, irsa)
- `envs/_shared/`  the composition every environment uses (symlinked in)
- `envs/<env>/`  per-env `terraform.tfvars`, `backend.tf`, `providers.tf`
- `global/backend/`  one-time bootstrap of the S3 state bucket + DynamoDB lock
- `scripts/`  plan.sh / apply.sh / destroy.sh <env>

## First run
1. `cd global/backend && terraform init && terraform apply`   (creates state bucket)
2. Fill in `CHANGE_ME` values in `envs/dev/terraform.tfvars` (account_suffix).
3. `./scripts/plan.sh dev`  then  `./scripts/apply.sh dev`
4. Copy the dev output `oidc_provider_arn` into uat/prod tfvars
   (`existing_oidc_provider_arn`), then plan/apply those.

## Requirements
- Terraform >= 1.6
- AWS credentials with admin-level access (apply creates IAM/EKS/RDS)

## Cost note
Each env is a full cluster. To save credits, point dev/uat/prod at one cluster
with three namespaces instead — only the tfvars change, not the structure.
Always `./scripts/destroy.sh <env>` when done testing.
