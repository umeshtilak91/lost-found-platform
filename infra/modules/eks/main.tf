# EKS cluster + one managed node group. Instance types default to
# Free-plan-eligible families (m7i-flex / c7i-flex). Enables IRSA so pods
# get scoped AWS permissions, and installs core addons.
module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.24"

  cluster_name    = "${var.name_prefix}-eks"
  cluster_version = var.cluster_version

  vpc_id                   = var.vpc_id
  subnet_ids               = var.private_subnet_ids
  control_plane_subnet_ids = var.private_subnet_ids

  cluster_endpoint_public_access       = true
  cluster_endpoint_public_access_cidrs = var.public_access_cidrs

  enable_irsa = true

  cluster_addons = {
    coredns                = {}
    kube-proxy             = {}
    vpc-cni                = {}
    eks-pod-identity-agent = {}
  }

  eks_managed_node_groups = {
    default = {
      instance_types = var.node_instance_types
      capacity_type  = var.capacity_type # ON_DEMAND or SPOT
      min_size       = var.node_min
      max_size       = var.node_max
      desired_size   = var.node_desired
      disk_size      = var.node_disk_gb
      labels         = { role = "app" }
    }
  }

  # Let the identity running Terraform administer the cluster.
  enable_cluster_creator_admin_permissions = true

  tags = var.tags
}
