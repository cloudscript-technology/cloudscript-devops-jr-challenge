locals {
  tags = {
    "environment" = var.environment
  }
}

locals {
  eks_managed_node_groups = {
    default = {
      name = "dev-ng"

      iam_role_name = "eks-ng-dev"

      instance_types = ["t3.micro"]
      capacity_type  = "ON_DEMAND"

      min_size     = 1
      max_size     = 1
      desired_size = 1

      subnet_ids = var.cluster-subnet-ids

      labels = {
        role = "general"
        env  = var.environment
      }

      tags = {
        Name = "eks-dev-node-group"
      }
    }
  }
}
