# Two roles GitHub Actions assumes via OIDC to run the INFRA pipeline:
#   - plan role  : read-only, assumed on pull requests
#   - apply role : write, assumed only on pushes to main (prod gated by GH Environment)
# No long-lived AWS keys ever live in GitHub.

data "aws_caller_identity" "current" {}

locals {
  # Reuse an existing GitHub OIDC provider if the account already has one.
  provider_arn = var.create_oidc_provider ? aws_iam_openid_connect_provider.github[0].arn : var.existing_oidc_provider_arn
  repo_sub     = "repo:${var.github_org}/${var.github_repo}"
}

resource "aws_iam_openid_connect_provider" "github" {
  count           = var.create_oidc_provider ? 1 : 0
  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = ["6938fd4d98bab03faadb97b34396831e3780aea1"]
}

# ---------- PLAN role: read-only, PRs from any branch ----------
data "aws_iam_policy_document" "plan_trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [local.provider_arn]
    }
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["${local.repo_sub}:pull_request", "${local.repo_sub}:ref:refs/heads/*"]
    }
  }
}

resource "aws_iam_role" "plan" {
  name                 = "${var.name_prefix}-tf-plan"
  assume_role_policy   = data.aws_iam_policy_document.plan_trust.json
  max_session_duration = 3600
  tags                 = var.tags
}

# ReadOnlyAccess lets `terraform plan` read every resource type without mutating.
resource "aws_iam_role_policy_attachment" "plan_readonly" {
  role       = aws_iam_role.plan.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

# Plan also needs to read+lock state (S3 + DynamoDB).
data "aws_iam_policy_document" "state_access" {
  statement {
    sid       = "StateBucket"
    actions   = ["s3:GetObject", "s3:PutObject", "s3:ListBucket"]
    resources = [var.state_bucket_arn, "${var.state_bucket_arn}/*"]
  }
  statement {
    sid       = "StateLock"
    actions   = ["dynamodb:GetItem", "dynamodb:PutItem", "dynamodb:DeleteItem"]
    resources = [var.lock_table_arn]
  }
}
resource "aws_iam_role_policy" "plan_state" {
  name   = "tf-state"
  role   = aws_iam_role.plan.id
  policy = data.aws_iam_policy_document.state_access.json
}

# ---------- APPLY role: write, only main (and tags) ----------
data "aws_iam_policy_document" "apply_trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [local.provider_arn]
    }
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      # Only the main branch can assume the write role. Prod is further gated
      # by a GitHub Environment with required reviewers in the workflow.
      values = ["${local.repo_sub}:ref:refs/heads/main", "${local.repo_sub}:ref:refs/tags/*"]
    }
  }
}

resource "aws_iam_role" "apply" {
  name                 = "${var.name_prefix}-tf-apply"
  assume_role_policy   = data.aws_iam_policy_document.apply_trust.json
  max_session_duration = 3600
  tags                 = var.tags
}

# Scope this down to the services Terraform manages. PowerUser + IAM is a common
# starting point; tighten per-service for stricter shops.
resource "aws_iam_role_policy_attachment" "apply_power" {
  role       = aws_iam_role.apply.name
  policy_arn = "arn:aws:iam::aws:policy/PowerUserAccess"
}
resource "aws_iam_role_policy_attachment" "apply_iam" {
  role       = aws_iam_role.apply.name
  policy_arn = "arn:aws:iam::aws:policy/IAMFullAccess" # EKS/IRSA/OIDC need IAM writes
}
resource "aws_iam_role_policy" "apply_state" {
  name   = "tf-state"
  role   = aws_iam_role.apply.id
  policy = data.aws_iam_policy_document.state_access.json
}
