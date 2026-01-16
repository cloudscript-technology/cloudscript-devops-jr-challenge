## Visão Geral da Solução

Este projeto tem como objetivo criar uma infraestrutura básica na AWS utilizando Terraform, de forma organizada e fácil de entender.


## Explicação da Arquitetura

A arquitetura criada utiliza uma VPC customizada na AWS, que serve como base de rede para os demais recursos.

Dentro da VPC são criadas subnets, que são utilizadas pelo cluster Amazon EKS. O EKS é um serviço gerenciado de Kubernetes, responsável por orquestrar os containers da aplicação.

Para que o cluster funcione corretamente, foi configurado um **Node Group**, que é o conjunto de máquinas (EC2) onde os pods do Kubernetes são executados. Foi utilizado um **Managed Node Group**, que facilita o gerenciamento dos nós, como escalabilidade e atualizações.


## Decisões Técnicas

- Utilização do Terraform para automatizar a criação da infraestrutura.
- Uso de módulos Terraform para reduzir código repetido e facilitar a manutenção.
- Utilização do serviço Amazon EKS para criação do cluster Kubernetes.
- Criação de um Managed Node Group para facilitar o gerenciamento das instâncias.


## Problemas que encontrei

- Inicialmente o Node Group falhou porque utilizei um tipo de instância que não era elegível para Free Tier. Ajustei para uma instância compatível e o cluster subiu corretamente.
- Declaração do environment no tfvars, dando diversos erros e a solução que encontrei foi criar um locals para ele.
- Encontrar o ID da VPC e da Subnet, como minha conta deu um problema e a resposta do suporte era de 24hrs, tive que implementar um "data" para encontrar os ips e seguir no projeto.


## Pontos de Melhoria

- Configurar o backend remoto do Terraform utilizando S3 e DynamoDB.
- Criar pipelines de CI/CD para validação automática do código Terraform.
- Adicionar monitoramento e logs para o cluster (CloudWatch, Grafana)
- Separar a infraestrutura em três repositórios diferentes, cada um responsável por uma parte específica:

- **VPC**: responsável pela criação da rede na AWS
- **EKS**: responsável pela criação do cluster Kubernetes
- **S3**: responsável pela criação de um bucket, que em um cenário real poderia ser utilizado para armazenar o estado do Terraform

Essa separação ajuda a manter o código mais organizado, facilita a manutenção e torna mais simples a reutilização dos projetos no futuro.

## Como executar o projeto

1. Clonar o repositório
2. Acessar o diretório da infraestrutura
3. Inicializar o Terraform:
   terraform init
4. Validar o plano de execução:
   terraform plan -var-file=inventories/dev/terraform.tfvars
5. Aplicar a infraestrutura:
   terraform apply -var-file=inventories/dev/terraform.tfvars