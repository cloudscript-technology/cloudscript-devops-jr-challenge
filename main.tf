# Verifica as AZs disponíveis no AWS
data "aws_availability_zones" "available" {
  state = "available"
  # define a lista "aws_availability_zones.available" apenas com as AZs que estão disponíveis
}

locals {
  azs = slice(data.aws_availability_zones.available.names, 0, var.az_count)
  # Função slice() = slice(lista, start, end)
  # azs = ["us-east-1a", "us-east-1b", "us-east-1c"]

  # Determina os CIDRs das subnets public e private baseado na quantidade de AZs.
  public_subnets  = [for i in range(var.az_count) : cidrsubnet(var.vpc_cidr, 8, i)]
  private_subnets = [for i in range(var.az_count) : cidrsubnet(var.vpc_cidr, 8, i + 100)]
  # Para Cada AZ (Baseado na quantidade escolhida nas variáveis) 
  # O Terraform cria duas subnets diferentes (public e private)
  # Separando a faixa privada para um numero distante para que não seja confundida com a publica.
  # private_subnets = [for i in range(var.az_count) : cidrsubnet(var.vpc_cidr, 8, i + 100)]
  # cidrsubnet("10.0.0.0/16", 8, 100) → 10.0.100.0/24
  # cidrsubnet("10.0.0.0/16", 8, 101) → 10.0.101.0/24

  # Cria tags para os recursos
  tags = {
    Project     = "CloudScriptDevopsJr"
    Environment = "Production"
    ManagedBy   = "Terraform"
    Team        = "Devops"
    Application = "Devops"
    User        = "Thiago"
  }
}
