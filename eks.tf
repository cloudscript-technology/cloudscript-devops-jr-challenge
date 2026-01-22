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

    cluster_security_group_additional_rules = {
      ingress_vpc_api_443 = {
        description = "Allow VPC CIDR to access Kubernetes API server"
        protocol    = "tcp"
        from_port   = 443
        to_port     = 443
        type        = "ingress"
        cidr_blocks = [module.vpc.vpc_cidr_block]
      }
    }

    

    # Core EKS add-ons for networking and cluster services
    cluster_addons = {
      vpc-cni = {
        most_recent              = true
        resolve_conflicts        = "OVERWRITE"
        resolve_conflicts_on_create = "OVERWRITE"
      }
      coredns = {
        most_recent              = true
        resolve_conflicts        = "OVERWRITE"
        resolve_conflicts_on_create = "OVERWRITE"
        configuration_values = jsonencode({
          nodeSelector = {
            nodepool = "system"
            workload = "system"
          }
          tolerations = [
            {
              key = "dedicated"
              operator = "Equal"
              value = "system"
              effect = "NoSchedule"
            }
          ]
        })
      }
      kube-proxy = {
        most_recent              = true
        resolve_conflicts        = "OVERWRITE"
        resolve_conflicts_on_create = "OVERWRITE"
      }
      
    }

    eks_managed_node_group_defaults = {
      tags = local.tags
    }
    
    access_entries = var.eks_access_entries

    eks_managed_node_groups = var.eks_managed_node_groups
    tags = local.tags # Adicionando as tags que foram criadas no locals do arquivo main.tf


}

