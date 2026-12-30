variable "name_prefix" { type = string }
variable "github_org" { type = string }
variable "github_repo" { type = string }
variable "allowed_branches" {
  type    = list(string)
  default = ["main"]
}
variable "ecr_repository_arns" { type = list(string) }
variable "create_oidc_provider" {
  type    = bool
  default = true
}
variable "existing_oidc_provider_arn" {
  type    = string
  default = ""
}
variable "tags" {
  type    = map(string)
  default = {}
}
