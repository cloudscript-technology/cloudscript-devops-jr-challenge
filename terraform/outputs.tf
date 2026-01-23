output "vpc_id" {
  description = "ID da VPC"
  value       = module.vpc.vpc_id
}

output "private_subnets" {
  description = "lista de IDs subnets privadas"
  value       = module.vpc.private_subnets
}

output "public_subnets" {
  description = "List de IDs subnets públicas"
  value       = module.vpc.public_subnets
}

output "cluster_name" {
  description = "Name do cluster EKS"
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "Endpoint para o EKS control plane"
  value       = module.eks.cluster_endpoint
}

output "cluster_security_group_id" {
  description = "Id do grupo de segurançada atachado no cluster EKS"
  value       = module.eks.cluster_security_group_id
}

output "cluster_certificate_authority_data" {
  description = "Base64 certificate encoded"
  value       = module.eks.cluster_certificate_authority_data
  sensitive   = true
}

output "region" {
  description = "AWS region"
  value       = var.aws_region
}
