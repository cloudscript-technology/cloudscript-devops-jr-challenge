module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.0"

  name               = var.cluster-name
  kubernetes_version = var.cluster-kubernetes-version

  endpoint_public_access = true

  enable_cluster_creator_admin_permissions = true

  vpc_id     = var.cluster-vpc-id
  subnet_ids = var.cluster-subnet-ids

  eks_managed_node_groups = local.eks_managed_node_groups

  tags = local.tags
}
