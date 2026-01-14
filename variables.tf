variable "vpc_name" {
  description = "Nome da VPC"
  type        = string
  default     = "vpc-cloudscript-challenge"
}

variable "network_azs" {
  description = "Lista de Zonas de Disponibilidade para subnets"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "cluster_name" {
  description = "Nome do cluster EKS"
  type        = string
  default     = "cluster-cloudscript-challenge"
}

variable "bucket_name" {
  description = "Nome do bucket S3"
  type        = string
  default     = "tfstate-cloudscript-challenge"
}