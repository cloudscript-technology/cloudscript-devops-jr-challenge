# CloudScript DevOps Jr Challenge - Terraform (VPC + EKS)

## Visão geral da solução
Este repositório contém uma infraestrutura como código (IaC) em Terraform para provisionar na AWS:

- **VPC** com subnets **públicas** e **privadas** distribuídas em múltiplas **Availability Zones**
- **NAT Gateway** (single) para saída à internet a partir das subnets privadas
- **EKS (Amazon Kubernetes Service)** com endpoint **privado** (sem exposição pública)
- **Managed Node Group** (com suporte a instâncias Spot, configurável via variável)

O objetivo é entregar uma base segura e reutilizável para execução de workloads em Kubernetes, com rede segregada e boas práticas mínimas de versionamento de módulos.

## Arquitetura
### Componentes principais
- **Terraform AWS Provider**
- **Módulo VPC**: `terraform-aws-modules/vpc/aws` (versão fixada)
- **Módulo EKS**: `terraform-aws-modules/eks/aws` (versão fixada)

### Topologia de rede
- **VPC**: CIDR definido por `var.vpc_cidr` (padrão `10.0.0.0/16`)
- **Subnets públicas**: uma por AZ (geradas via `cidrsubnet`)
- **Subnets privadas**: uma por AZ (geradas via `cidrsubnet`, faixa separada)
- **NAT Gateway**: habilitado e único (`single_nat_gateway = true`)
- **DNS**: `enable_dns_support` e `enable_dns_hostnames` habilitados

### EKS
- Cluster criado nas **subnets privadas**
- **Endpoint público desabilitado** (`cluster_endpoint_public_access = false`)
- **Endpoint privado habilitado** (`cluster_endpoint_private_access = true`)
- Regra adicional no security group do cluster permitindo acesso ao API Server **somente a partir do CIDR da VPC** (porta 443)
- **IRSA** habilitado (`enable_irsa = true`)

### Tags
Tags comuns são definidas em `locals` e aplicadas nos módulos. Também são adicionadas tags necessárias em subnets para suporte a provisionamento de Load Balancers no Kubernetes:

- Subnet pública: `kubernetes.io/role/elb = 1`
- Subnet privada: `kubernetes.io/role/internal-elb = 1`
- Ambas: `kubernetes.io/cluster/${var.cluster_name} = shared`

## Como executar (Terraform)
### Pré-requisitos
- **Terraform** `>= 1.5.0`
- **AWS CLI** configurada com credenciais válidas
- Permissões AWS para criar VPC, subnets, NAT, EKS, IAM, etc.

### Variáveis obrigatórias
As variáveis abaixo **não possuem default** e devem ser informadas:

- `project_name`
- `environment`

Você pode fornecer via `-var`, `terraform.tfvars` ou variáveis de ambiente `TF_VAR_*`.

### Exemplo de arquivo `terraform.tfvars`
Crie um arquivo `terraform.tfvars` na raiz do projeto (opcional):
Também deixei um arquivo de exemplo em `environment/prod/prod.tfvars.example` no repositorio.

```hcl
project_name = "CloudScriptDevopsJr"
environment  = "prod"
region       = "us-east-1"

vpc_cidr = "10.0.0.0/16"
az_count = 3

cluster_name        = "core-eks"
kubernetes_version  = "1.34"

eks_managed_node_groups = {
  default = {
    instance_types = ["a1.medium"]
    min_size       = 1
    max_size       = 2
    desired_size   = 1
    capacity_type  = "SPOT"
    ami_type       = "AL2_x86_64"
  }
}
```

### 1) Inicializar
```bash
terraform init
```

### 2) Validar (opcional, recomendado)
```bash
terraform fmt -check
terraform validate
```

### 3) Planejar
```bash
terraform plan -out tfplan
```

### 4) Aplicar
```bash
terraform apply tfplan
```

### 5) Outputs
Após o apply, alguns valores úteis ficam disponíveis:

- `vpc_id`
- `public_subnets`
- `private_subnets`
- `eks_cluster_endpoint`
- `eks_cluster_security_group_id`

Para listar:
```bash
terraform output
```

### 6) Diagrama de Exemplo
![Diagrama da infraestrutura, vpc e eks](diagrams/diagram.jpg)


## Observações importantes
### Acesso ao EKS (endpoint privado)
Como o cluster foi configurado com endpoint **privado**, você só conseguirá acessar o Kubernetes API a partir de:

- Uma máquina dentro da VPC (ex.: EC2/bastion), ou
- VPN / Direct Connect / Client VPN para a VPC, ou
- Outro ambiente com roteamento/peering adequado

Isso é intencional para reduzir superfície de ataque.

## Backend remoto (S3) - opcional
Existe um exemplo em `backend.tf` para armazenar o state em S3 (comentado). Para usar:

- Descomente o bloco de backend
- Garanta que o bucket exista previamente
- **Não** comite dados sensíveis no repositório (prefira variáveis de ambiente)

Depois, rode novamente:

```bash
terraform init -reconfigure
```

## Decisões técnicas tomadas
- **Uso de módulos oficiais/consagrados** (`terraform-aws-modules/vpc/aws` e `terraform-aws-modules/eks/aws`) para reduzir código “na unha” e aumentar confiabilidade.
- **Pin de versões** dos módulos para evitar que atualizações quebrem a infraestrutura.
- **EKS com endpoint privado**, alinhado a uma postura de segurança mais restritiva.
- **Subnets privadas** para nós do cluster, reduzindo exposição direta.
- **NAT Gateway único** para simplificar e reduzir custo (com trade-off de HA).
- **IRSA habilitado** para permitir integração segura entre pods e serviços AWS sem credenciais estáticas.

## Pontos de melhoria (roadmap)
- **State remoto + lock** (S3 + DynamoDB) e segregação por ambiente.
- **Estruturar ambientes** (ex.: `environments/dev`, `environments/prod` ou workspaces), já que a pasta `environments/` existe mas ainda não está integrada.
- **Alta disponibilidade de NAT**: `one_nat_gateway_per_az = true` para eliminar SPOF (maior custo).
- **Acesso ao cluster**: adicionar solução de acesso (bastion, SSM Session Manager, Client VPN) e documentação de `kubectl`/`aws eks update-kubeconfig`.
- **Políticas/controles**:
  - EKS add-ons (CoreDNS, kube-proxy, VPC CNI) gerenciados via Terraform
  - KMS para secrets encryption
  - Network Policies (ex.: Calico) e controles de egress
- **Node groups**: ajustar família de instância e arquitetura (`a1.medium` é ARM; validar compatibilidade de workloads e `ami_type`).
- **CI**: pipeline com `terraform fmt`, `validate`, `tflint`, `checkov` e `terraform plan` automatizado.

## Como destruir (cleanup)
```bash
terraform destroy
```

## Estrutura de arquivos
- `providers.tf`: versão mínima do Terraform e provider AWS
- `variables.tf`: variáveis do projeto
- `main.tf`: `locals` (AZs, CIDRs das subnets, tags)
- `vpc.tf`: módulo VPC e tags de subnets para EKS/LB
- `eks.tf`: módulo EKS e configurações do cluster/node groups
- `outputs.tf`: outputs principais
- `backend.tf`: exemplo (comentado) de backend remoto S3