variable "environment" { type = string }
variable "region" {
  type    = string
  default = "ap-south-1"
}
variable "account_suffix" { type = string } # keeps S3 bucket name globally unique
variable "vpc_cidr" { type = string }
variable "azs" { type = list(string) }
variable "private_subnets" { type = list(string) }
variable "public_subnets" { type = list(string) }
variable "one_nat_per_az" {
  type    = bool
  default = false
}
variable "cluster_version" {
  type    = string
  default = "1.32"
}
variable "node_instance_types" {
  type    = list(string)
  default = ["m7i-flex.large"]
}
variable "capacity_type" {
  type    = string
  default = "ON_DEMAND"
}
variable "node_min" {
  type    = number
  default = 1
}
variable "node_max" {
  type    = number
  default = 3
}
variable "node_desired" {
  type    = number
  default = 2
}
variable "db_instance_class" {
  type    = string
  default = "db.t4g.micro"
}
variable "db_multi_az" {
  type    = bool
  default = false
}
variable "db_deletion_protection" {
  type    = bool
  default = false
}
variable "db_backup_days" {
  type    = number
  default = 7
}
variable "github_org" {
  type    = string
  default = "LoharG"
}
variable "github_repo" {
  type    = string
  default = "lost-and-found-platform"
}
variable "create_oidc_provider" {
  type    = bool
  default = true
}
variable "existing_oidc_provider_arn" {
  type    = string
  default = ""
}
