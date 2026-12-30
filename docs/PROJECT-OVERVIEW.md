# Project overview

A concise map of the Lost & Found platform: what it is, how it's built, how it's
deployed, and how to test it. For deeper detail see the other files in `docs/`.

## What it is

People report lost or found items, search by location, claim an item, pay a flat
platform fee (the reward is paid directly between people), chat, and a return
completes only when the owner confirms receipt.

| Layer | Technology |
|---|---|
| Frontend | Next.js 16 (App Router), React 19, Tailwind 4, TypeScript |
| Backend | Node.js 22, Express 5, zod, Passport, pino |
| Database | PostgreSQL 16 |
| Local dev | Docker Compose |
| Payments | Razorpay (test mode for all testing) |
| Location | Google Places (New) + Geocoding |
| Email | Resend (Mailpit/SMTP locally) |

## Repository layout

```
.
├── backend/                 Express API, migrations, tests
├── frontend/                Next.js app, Playwright e2e
├── deploy/helm/lost-found/  Helm chart (values, values-dev/uat/staging/production)
├── gitops/                  ArgoCD app-of-apps (platform add-ons + per-env apps)
├── infra/                   Terraform for AWS (modules + dev/uat/prod envs)
├── .github/workflows/       ci.yml (test/scan/build/push) + deploy.yml (tag bump)
└── docs/                    architecture, api, database, guides, this overview
```

## Architecture (deployed on AWS)

```
user → ALB (HTTPS) → web pods ─┐
                     api pods ─┼─ RDS PostgreSQL (private)
                               ├─ S3 (item photos)
                               └─ Secrets Manager (DB URL, keys)
   all pods run on an EKS cluster in private subnets; egress via NAT gateway
```

## Two pipelines (kept separate)

**Infra pipeline** — `infra/.github/workflows/terraform.yml`
```
PR → fmt + tflint + checkov → plan (commented on PR)
   → merge → apply dev → uat → prod   (prod gated by required reviewer)
```
AWS access is via GitHub OIDC roles (plan = read-only, apply = write). No stored
keys. State lives in S3 with a DynamoDB lock, one state per environment.

**App pipeline** — `.github/workflows/` + `gitops/`
```
push → ci.yml: test + scan + build + push images to ECR (OIDC role)
     → deploy.yml: bump image tag in gitops/envs/dev/values.yaml
     → ArgoCD (in cluster) syncs: migrate job → rolling update
dev auto-syncs; uat/prod promoted by pull requests (prod needs a reviewer)
```

## Environments

`dev` → `uat` → `prod`, same shape, different sizing. Prod uses a Multi-AZ
database, deletion protection, and more nodes. Placeholders (`ACCOUNT_ID`,
`CHANGE_ME`) in `infra/` must be filled per AWS account before applying.

## Product rules (must not change)

- A flat platform fee only; the reward is paid directly between people.
- Payment amount is fixed server-side.
- A return completes only when the owner confirms receipt.

## How to test

```bash
# Automated (no cloud needed)
npm run test:db && npm test            # backend unit + integration (real Postgres)
npm run e2e:up && npm run test:e2e     # Playwright, desktop + mobile
npm run test:e2e:razorpay              # real Razorpay TEST mode, two-user journey

# Manually, locally
npm run dev                            # http://localhost:3000 ; codes at :8025
```

Current verified status: backend 136/136, browser 129/129, Razorpay test-mode
two-user journey 8/8, Google Places/Geocoding 3/3, lint/typecheck/build/bundle
secret check/gitleaks all pass.

## First-time AWS setup

See `infra/docs/runbook.md` and `docs/deployment-aws.md`. In short: bootstrap the
Terraform state backend, create the OIDC/CI roles, apply `infra/envs/dev`, install
ArgoCD and the add-ons from `gitops/platform/`, set the repo variables, then push.
Always `infra/scripts/destroy.sh <env>` when a test environment is no longer needed.
