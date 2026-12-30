output "cluster_name" { value = module.eks.cluster_name }
output "cluster_endpoint" { value = module.eks.cluster_endpoint }
output "ecr_urls" { value = module.ecr.repository_urls }
output "db_endpoint" { value = module.rds.db_endpoint }
output "db_secret_arn" { value = module.rds.db_secret_arn }
output "photos_bucket" { value = module.s3_photos.bucket_name }
output "ci_role_arn" { value = module.github_oidc.ci_role_arn }
output "oidc_provider_arn" { value = module.eks.oidc_provider_arn }
