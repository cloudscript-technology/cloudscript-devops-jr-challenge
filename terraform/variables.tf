variable "aws_region" {
  description = "Região da AWS onde os recurso serão criados"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "nome do ambiente (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "project_name" {
  description = "Nome do Projeto"
  type        = string
  default     = "cloudscript-challenge"
}

variable "vpc_cidr" {
  description = "CIDR block para VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "Lista de zonas disponíveis"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks para subnets públicas"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks para subnets privadas"
  type        = list(string)
  default     = ["10.0.10.0/24", "10.0.20.0/24"]
}

variable "cluster_name" {
  description = "Nome do Cluster EKS"
  type        = string
  default     = "cloudscript-eks-cluster"
}

variable "cluster_version" {
  description = "versão do cluster Kubernetes"
  type        = string
  default     = "1.28"
}

variable "node_group_desired_size" {
  description = "número de nós de início"
  type        = number
  default     = 2
}

variable "node_group_min_size" {
  description = "número mínimo de worker nodes"
  type        = number
  default     = 1
}

variable "node_group_max_size" {
  description = "número máximo de worker nodes"
  type        = number
  default     = 3
}

variable "node_instance_types" {
  description = "Tipo de instância para o node group do EKS"
  type        = list(string)
  default     = ["t3.medium"]
}