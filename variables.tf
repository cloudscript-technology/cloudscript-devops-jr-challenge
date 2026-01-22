variable "project_name" {
  description = "Project name used for tagging and naming"
  type        = string
}

variable "environment" {
  description = "Environment name (e.g., dev, staging, prod)"
  type        = string
}

variable "region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "az_count" {
  description = "Number of Availability Zones to use"
  type        = number
  default     = 3
}

variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
  default     = "core-eks"
}


variable "kubernetes_version" {
  description = "Kubernetes version for EKS"
  type        = string
  default     = "1.34"
}

variable "eks_managed_node_groups" {
  description = "Map of EKS managed node groups configuration"
  type        = any
  default = {
    default = {
      instance_types = ["a1.medium"]
      min_size       = 1
      max_size       = 2
      desired_size   = 1
      capacity_type  = "SPOT"
      ami_type       = "AL2_x86_64"
    }
  }
}

variable "eks_access_entries" {
  description = "Map of IAM principals to grant EKS access"
  type        = any
  default     = {}
}
