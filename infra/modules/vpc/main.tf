# VPC with public + private subnets across N AZs and a single NAT gateway
# (single NAT keeps cost down; prod can set one_nat_per_az = true).
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 5.8"

  name = "${var.name_prefix}-vpc"
  cidr = var.cidr

  azs             = var.azs
  private_subnets = var.private_subnets
  public_subnets  = var.public_subnets

  enable_nat_gateway     = true
  single_nat_gateway     = !var.one_nat_per_az
  one_nat_gateway_per_az = var.one_nat_per_az
  enable_dns_hostnames   = true
  enable_dns_support     = true

  # Tags that let the AWS Load Balancer Controller discover subnets.
  public_subnet_tags  = { "kubernetes.io/role/elb" = "1" }
  private_subnet_tags = { "kubernetes.io/role/internal-elb" = "1" }

  tags = var.tags
}
