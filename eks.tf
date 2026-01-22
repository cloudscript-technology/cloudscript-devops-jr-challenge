module "eks" {
    source  = "terraform-aws-modules/eks/aws" # Fonte do módulo EKS da AWS
    version = "~> 20.17" # Novamente definimos a versão do módulo para evitar atualizações inesperadas e problemas de compatibilidade.

    cluster_name    = var.cluster_name
    cluster_version = var.kubernetes_version

    vpc_id     = module.vpc.vpc_id 
    subnet_ids = module.vpc.private_subnets 

    cluster_endpoint_public_access  = false # Desabilita acesso público ao endpoint do cluster
    cluster_endpoint_private_access = true # Habilita acesso privado ao endpoint do cluster (Ou seja, só acessível dentro da VPC)

    enable_irsa = true # Habilita IRSA (IAM Roles for Service Accounts) para permitir que pods acessem serviços da AWS sem precisar de credenciais.

    enable_cluster_creator_admin_permissions = true # Concede permissões de administrador ao criador do cluster (Terraform)

    tags = local.tags # Adicionando as tags que foram criadas no locals do arquivo main.tf

}