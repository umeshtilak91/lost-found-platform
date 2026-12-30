# Composition shared by dev / uat / prod. Each env symlinks this file and
# supplies its own terraform.tfvars + backend.tf. Behaviour is identical;
# only sizes, AZ count, multi_az and protection flags change per env.

locals {
  name_prefix = "lf-${var.environment}"
  tags = {
    Project     = "lost-found"
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

module "vpc" {
  source          = "../../modules/vpc"
  name_prefix     = local.name_prefix
  cidr            = var.vpc_cidr
  azs             = var.azs
  private_subnets = var.private_subnets
  public_subnets  = var.public_subnets
  one_nat_per_az  = var.one_nat_per_az
  tags            = local.tags
}

module "ecr" {
  source       = "../../modules/ecr"
  repositories = ["lost-found-api", "lost-found-web"]
  keep_images  = 20
  force_delete = var.environment == "dev"
  tags         = local.tags
}

module "eks" {
  source              = "../../modules/eks"
  name_prefix         = local.name_prefix
  cluster_version     = var.cluster_version
  vpc_id              = module.vpc.vpc_id
  private_subnet_ids  = module.vpc.private_subnets
  node_instance_types = var.node_instance_types
  capacity_type       = var.capacity_type
  node_min            = var.node_min
  node_max            = var.node_max
  node_desired        = var.node_desired
  tags                = local.tags
}

module "rds" {
  source                     = "../../modules/rds"
  name_prefix                = local.name_prefix
  vpc_id                     = module.vpc.vpc_id
  private_subnet_ids         = module.vpc.private_subnets
  allowed_security_group_ids = [module.eks.node_security_group_id]
  instance_class             = var.db_instance_class
  multi_az                   = var.db_multi_az
  deletion_protection        = var.db_deletion_protection
  skip_final_snapshot        = var.environment == "dev"
  backup_retention_days      = var.db_backup_days
  tags                       = local.tags
}

module "s3_photos" {
  source        = "../../modules/s3"
  bucket_name   = "${local.name_prefix}-photos-${var.account_suffix}"
  force_destroy = var.environment == "dev"
  tags          = local.tags
}

# CI role to push images to ECR (OIDC provider created only in dev to avoid
# duplicates; uat/prod reuse it by ARN).
module "github_oidc" {
  source                     = "../../modules/iam-github-oidc"
  name_prefix                = local.name_prefix
  github_org                 = var.github_org
  github_repo                = var.github_repo
  ecr_repository_arns        = module.ecr.repository_arns
  create_oidc_provider       = var.create_oidc_provider
  existing_oidc_provider_arn = var.existing_oidc_provider_arn
  tags                       = local.tags
}
