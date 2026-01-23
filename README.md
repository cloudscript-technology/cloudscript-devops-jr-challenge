# CloudScript Technology - Desafio DevOps Júnior

Infraestrutura como código para provisionamento de VPC customizada e cluster Amazon EKS utilizando Terraform.

## Sobre o Projeto

O projeto implementa uma infraestrutura completa na AWS contendo:

- VPC customizada com subnets públicas e privadas
- Cluster Amazon EKS com managed node group
- NAT Gateway para acesso à internet dos nodes
- Configuração multi-AZ para alta disponibilidade

##  Tecnologias

- **Terraform** >= 1.0
- **AWS Provider** ~> 5.0
- **Módulos da comunidade:**
  - terraform-aws-modules/vpc/aws
  - terraform-aws-modules/eks/aws

##  Estrutura do Projeto
```
terraform/
├── versions.tf      # Versões do Terraform e providers
├── providers.tf     # Configuração AWS + tags
├── variables.tf     # Variáveis configuráveis
├── outputs.tf       # Informações de saída
├── main.tf          # Documentação
├── vpc.tf           # Recursos de rede
└── eks.tf           # Cluster EKS
```

##  Pré-requisitos

- Terraform instalado (>= 1.0)
- AWS CLI configurado com credenciais válidas
- kubectl instalado

##  Como Executar
```bash
# Clone o repositório
git clone https://github.com/cloudscript-technology/cloudscript-devops-jr-challenge.git 
cd cloudscript-devops-challenge/terraform

# Inicializar Terraform
terraform init

# Validar configuração
terraform validate

# Ver o que será criado
terraform plan

# Provisionar infraestrutura
terraform apply
# Digite 'yes' quando solicitado
# Aguarde ~15-20 minutos

# Configurar kubectl
aws eks update-kubeconfig --name cloudscript-eks --region us-east-1

# Verificar cluster
kubectl get nodes
kubectl get pods -n kube-system
```

##  Arquitetura

![Arquitetura AWS](docs/arquitetura.png)

A infraestrutura criada contém:

**Rede:**
- 1 VPC (10.0.0.0/16)
- 2 Subnets públicas (10.0.1.0/24, 10.0.2.0/24)
- 2 Subnets privadas (10.0.10.0/24, 10.0.20.0/24)
- 1 Internet Gateway
- 1 NAT Gateway
- Distribuição em 2 Availability Zones (us-east-1a, us-east-1b)

**Compute:**
- 1 EKS Cluster (Kubernetes 1.31)
- 1 Managed Node Group
- 2 nodes t3.medium (2 vCPUs, 4GB RAM cada)
- Auto-scaling configurado (min: 1, max: 3, desired: 2)

##  Decisões Técnicas

### Por que usar módulos da comunidade?

Escolhi usar os módulos `terraform-aws-modules` porque:
- São amplamente testados e mantidos
- Implementam boas práticas automaticamente
- Economizam tempo de desenvolvimento
- Reduzem chances de erro

### Por que single NAT Gateway?

Utilizei apenas 1 NAT Gateway para otimizar custos (~$32/mês economizados). Em produção, recomendo 1 NAT por AZ para alta disponibilidade.

### Por que nodes em subnets privadas?

Nodes ficam em subnets privadas por segurança - não estão expostos diretamente à internet. Eles acessam a internet apenas via NAT Gateway para downloads/updates.

### Por que endpoint público do EKS?

Deixei o endpoint público para facilitar acesso via kubectl do ambiente local. Em produção, seria privado + VPN.

### Backend do Terraform

Não configurei backend remoto (S3 + DynamoDB) para simplificar o setup inicial. Em um cenário real de produção, o backend remoto seria essencial para:
- Compartilhar state entre o time
- Lock de estado (prevenir conflitos)
- Backup automático
- Auditoria

Configuração que seria usada:
```hcl
terraform {
  backend "s3" {
    bucket         = "empresa-terraform-state"
    key            = "eks/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-state-lock"
  }
}
```

##  Custos Estimados

**Importante:** Manter essa infraestrutura ativa custa aproximadamente **$180-190/mês**

Breakdown:
- EKS Control Plane: ~$73/mês
- 2x EC2 t3.medium: ~$61/mês
- NAT Gateway: ~$33/mês
- EBS + Data Transfer: ~$15/mês

**Importante:** Sempre execute `terraform destroy` após testes!

##  Destruir Recursos

Para evitar custos:
```bash
terraform destroy
# Digite 'yes'
# Aguarde ~10-15 minutos
```

Depois verifique manualmente no console AWS se algum recurso ficou órfão (Load Balancers, Elastic IPs, etc).

## 🔧 Dificuldades Encontradas

Durante o desenvolvimento encontrei alguns desafios:

1. **Nome do node group muito longo** - AWS tem limite de 38 caracteres. Solução: encurtei os nomes das variáveis.

2. **Versão 1.28 do Kubernetes descontinuada** - Versão inicial não estava mais disponível. Solução: atualizei para 1.31.

3. **Warnings de depreciação** - Módulos da comunidade ainda usam recursos antigos. Não afeta funcionamento, mas em produção eu monitoraria para atualizar futuramente.

##  Melhorias Futuras

Pontos que implementaria em produção:

**Segurança:**
- Endpoint privado do EKS + VPN
- IRSA (IAM Roles for Service Accounts)
- Secrets Manager para credenciais
- Network Policies no Kubernetes

**Observabilidade:**
- CloudWatch Container Insights
- Prometheus + Grafana
- Logging centralizado

**Escalabilidade:**
- Cluster Autoscaler
- Spot Instances para economizar custos
- Múltiplos node groups

**Automação:**
- Backend remoto (S3 + DynamoDB)
- CI/CD com GitHub Actions
- Validação automática (tflint, tfsec)
- Ambientes separados (dev/staging/prod)

##  Ferramentas de Apoio

Durante o desenvolvimento deste projeto, utilizei **Claude (Anthropic)** como ferramenta de apoio para:

- Explicações técnicas sobre conceitos de AWS e Terraform
- Validação de decisões de arquitetura
- Revisão de boas práticas de IaC
- Debugging de erros encontrados durante o desenvolvimento


##  Referências

- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS EKS Best Practices](https://aws.github.io/aws-eks-best-practices/)
- [Conventional Commits](https://www.conventionalcommits.org/)

---

Desenvolvido por Franck Patrick como parte do processo seletivo DevOps Júnior - CloudScript Technology