# CloudScript Technology DevOps Challenge

## Introdução

Esse projeto é uma implementação do desafio para a vaga de Jr DevOps Engineer da CloudScript. Para tal, foram utilizados Amazon Web Services (AWS) e Terraform para o provisionamento de uma VPC customizada e um cluster Amazon Elastic Kubernetes Service (EKS) minimamente funcional.

## Arquitetura

O desenho a seguir busca representar a arquitetura utilizada na AWS para satisfazer os requisitos mínimos esperados do desafio, seguindo boas práticas de alta disponibilidade com o uso de mais de uma Zona de Disponibilidade (AZ).

- 1 VPC com CIDR customizado
- 4 subnets divididas em públicas e privadas, sendo 2 por AZ
- Internet Gateway para permitir acesso externo
- NAT Gateway para as subnets privadas, permitindo comunicação externa com segurança
- Cluster EKS com um Node Group gerenciado composto por no mínimo uma e no máximo duas instâncias EC2 

A quantidade de recursos provisionados foi pensada para gerar baixo custo durante os testes do desafio

![Diagrama de arquitetura do projeto](./diagrama_aws.png)

## Estrutura do projeto

- `provider.tf`: responsável pelo provider a ser utilizado pelo Terraform
- `backend.tf`: responsável pelo backend do Terraform
- `eks.tf`: responsável pelo provisionamento do cluster e o node group
- `network.tf`: responsável pelo provisionamento de rede (como VPC, subnets, gateways, tabelas de roteamento, etc)
- `outputs.tf`: responsável por gerar outputs relativos ao provisionamento ao final do processo
- `variables.tf`: contém as variáveis utilizadas pelos módulos

## Como executar e testar

Para executar o Terraform, é necessário inicialmente criar um bucket S3 para o armazenamento do `terraform.tfstate`. Isso pode ser feito de maneira manual no console da AWS ou via CLI.

- **Manualmente**: crie um bucket chamado `tfstate-cloudscript-challenge` em `us-east-1`

- **Via CLI**:

``` bash
  aws s3api create-bucket \
  --bucket tfstate-cloudscript-challenge \
  --region us-east-1
```

Certifique-se de ter as credenciais da AWS configuradas em seu ambiente com uma identidade com as permissões necessárias. Em seguida, rode os seguintes comandos no terminal:

``` bash
  terraform init

  # verificar se não há erros de configuração
  terraform validate

  # validar a infraestrutura a ser provisionada
  terraform plan

  terraform apply
```

Com a infraestrutura provisionada, um teste pode ser feito para verificar o funcionamento mínimo. Para isso, via CLI, com a identidade utilizada para o provisionamento, rode os seguintes comandos:

``` bash
  # para se autenticar ao cluster
  aws eks update-kubeconfig \
    --region us-east-1 \
    --name cluster-cloudscript-challenge

  # verificar nodes
  kubectl get nodes

  # criar um Pod simples para teste
  kubectl run pod-teste \
  --image=nginx \
  --restart=Never

  # verificar se o pod foi criado com sucesso
  kubectl get pods
```