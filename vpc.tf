locals {
  # Extrai as letras das AZs (por exemplo, "us-east-1a" -> "a")
  az_suffixes = [for az in local.azs : regex("[a-z]+$", az)]

  public_subnet_names  = [for s in local.az_suffixes : "${var.project_name}-${var.environment}-subnet-public-${s}"]
  private_subnet_names = [for s in local.az_suffixes : "${var.project_name}-${var.environment}-subnet-private-${s}"]
  # Cria um nome para cada subnet public e private baseado na AZ.
  # project_name = "CloudScriptDevopsJr"
  # environment  = "prod"
  # az_suffixes  = ["a", "b", "c"]
  # Então os nomes das subnets serão:
  # public_subnet_names  = ["CloudScriptDevopsJr-prod-subnet-public-a", "CloudScriptDevopsJr-prod-subnet-public-b", "CloudScriptDevopsJr-prod-subnet-public-c"]
  # private_subnet_names = ["CloudScriptDevopsJr-prod-subnet-private-a", "CloudScriptDevopsJr-prod-subnet-private-b", "CloudScriptDevopsJr-prod-subnet-private-c"]
}


module "vpc" {
  source  = "terraform-aws-modules/vpc/aws" # Fonte do módulo VPC da AWS
  version = "~> 5.8" # Define a versão do módulo para que não seja "latest", assim caso haja uma atualização do módulo, não quebraria a infraestrutura terraform.

  name = "${var.project_name}-${var.environment}-vpc"
  cidr = var.vpc_cidr

  azs             = local.azs
  public_subnets  = local.public_subnets
  private_subnets = local.private_subnets

  public_subnet_names  = local.public_subnet_names
  private_subnet_names = local.private_subnet_names

  enable_nat_gateway   = true
  single_nat_gateway   = true
  enable_dns_hostnames = true
  enable_dns_support   = true

  # Tags required by EKS and AWS LB Controller
  # Adicionando já as tags que serão usadas pelo EKS e AWS LB Controller
  public_subnet_tags = {
    "kubernetes.io/role/elb"                    = "1"
    "kubernetes.io/cluster/${var.cluster_name}" = "shared"
  }

  private_subnet_tags = {
    "kubernetes.io/role/internal-elb"           = "1"
    "kubernetes.io/cluster/${var.cluster_name}" = "shared"
  }

  tags = local.tags # Adicionando as tags que foram criadas no locals do arquivo main.tf
}
