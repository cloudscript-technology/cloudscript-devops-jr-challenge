locals {
  # Extract AZ suffix letters (e.g., "us-east-1a" -> "a")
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