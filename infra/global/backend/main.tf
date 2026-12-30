# One-time bootstrap. Creates the S3 bucket + DynamoDB table that hold and lock
# Terraform state for every environment. Run this FIRST with local state:
#   cd global/backend && terraform init && terraform apply
# Afterwards every env/* uses this bucket via its backend.tf.

terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.60"
    }
  }
}

provider "aws" {
  region = var.region
}

variable "region" {
  type    = string
  default = "ap-south-1"
}

variable "state_bucket" {
  type    = string
  default = "lost-found-tfstate"
}

variable "lock_table" {
  type    = string
  default = "lost-found-tflock"
}

resource "aws_s3_bucket" "state" {
  bucket        = var.state_bucket
  force_destroy = false
  tags = {
    Project = "lost-found"
    Purpose = "terraform-state"
  }
}

resource "aws_s3_bucket_versioning" "state" {
  bucket = aws_s3_bucket.state.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "state" {
  bucket = aws_s3_bucket.state.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "state" {
  bucket                  = aws_s3_bucket.state.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_dynamodb_table" "lock" {
  name         = var.lock_table
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"
  attribute {
    name = "LockID"
    type = "S"
  }
  tags = {
    Project = "lost-found"
    Purpose = "terraform-lock"
  }
}

output "state_bucket" { value = aws_s3_bucket.state.id }
output "lock_table" { value = aws_dynamodb_table.lock.name }
