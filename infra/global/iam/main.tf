# Creates the GitHub OIDC provider (once) and the Terraform plan/apply roles
# the infra pipeline assumes. Run after global/backend. Uses remote state.
terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.60"
    }
  }
  backend "s3" {
    bucket         = "lost-found-tfstate-ACCOUNT_ID"
    key            = "global/iam/terraform.tfstate"
    region         = "ap-south-1"
    dynamodb_table = "lost-found-tflock"
    encrypt        = true
  }
}

provider "aws" {
  region = var.region
}

variable "region" {
  type    = string
  default = "ap-south-1"
}
variable "github_org" {
  type    = string
  default = "LoharG"
}
variable "infra_repo" {
  type    = string
  default = "lost-found-infra"
}
variable "state_bucket" {
  type    = string
  default = "lost-found-tfstate-ACCOUNT_ID"
}
variable "lock_table" {
  type    = string
  default = "lost-found-tflock"
}

data "aws_caller_identity" "me" {}

module "tf_ci" {
  source               = "../../modules/iam-terraform-ci"
  name_prefix          = "lost-found"
  github_org           = var.github_org
  github_repo          = var.infra_repo
  state_bucket_arn     = "arn:aws:s3:::${var.state_bucket}"
  lock_table_arn       = "arn:aws:dynamodb:${var.region}:${data.aws_caller_identity.me.account_id}:table/${var.lock_table}"
  create_oidc_provider = true # first creation of the GH OIDC provider in this account
  tags = {
    Project = "lost-found"
    Purpose = "infra-ci"
  }
}

output "TF_PLAN_ROLE_ARN" { value = module.tf_ci.plan_role_arn }
output "TF_APPLY_ROLE_ARN" { value = module.tf_ci.apply_role_arn }
