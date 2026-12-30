output "ci_role_arn" { value = aws_iam_role.ci_ecr_push.arn }
output "oidc_provider_arn" { value = local.provider_arn }
