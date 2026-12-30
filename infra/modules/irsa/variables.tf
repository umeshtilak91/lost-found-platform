variable "name_prefix" { type = string }
variable "namespace" { type = string }
variable "service_account" { type = string }
variable "oidc_provider_arn" { type = string }
variable "oidc_provider" { type = string } # issuer host/path without https://
variable "policy_json" {
  type    = string
  default = ""
}
variable "tags" {
  type    = map(string)
  default = {}
}
