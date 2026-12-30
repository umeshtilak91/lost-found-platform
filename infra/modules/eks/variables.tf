variable "name_prefix" { type = string }
variable "cluster_version" {
  type    = string
  default = "1.32"
}
variable "vpc_id" { type = string }
variable "private_subnet_ids" { type = list(string) }
variable "public_access_cidrs" {
  type    = list(string)
  default = ["0.0.0.0/0"]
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
variable "node_disk_gb" {
  type    = number
  default = 30
}
variable "tags" {
  type    = map(string)
  default = {}
}
