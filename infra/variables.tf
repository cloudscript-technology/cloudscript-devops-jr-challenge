variable "region" {
  description = "The AWS region to deploy resources in"
  type        = string
  default     = "us-east-1"
}

variable "cluster-name" {
  description = "The name of the EKS cluster"
  type        = string
}

variable "cluster-kubernetes-version" {
  description = "The Kubernetes version for the EKS cluster"
  type        = string
}

variable "cluster-vpc-id" {
  description = "The VPC ID where the EKS cluster will be deployed"
  type        = string
}

variable "cluster-subnet-ids" {
  description = "The subnet IDs (PRIVATE) for the EKS cluster and node group"
  type        = list(string)
}

variable "environment" {
  description = "The deployment environment (e.g., dev, staging, prod)"
  type        = string
}
