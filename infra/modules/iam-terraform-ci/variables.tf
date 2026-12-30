variable "name_prefix" { type = string }
variable "github_org" { type = string }
variable "github_repo" { type = string } # the INFRA repo
variable "state_bucket_arn" { type = string }
variable "lock_table_arn" { type = string }
variable "create_oidc_provider" {
  type    = bool
  default = false
}
variable "existing_oidc_provider_arn" {
  type    = string
  default = ""
}
variable "tags" {
  type    = map(string)
  default = {}
}
