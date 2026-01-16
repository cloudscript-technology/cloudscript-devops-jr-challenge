## Visão Geral da Solução

Este projeto tem como objetivo provisionar uma infraestrutura básica na AWS utilizando Terraform, com foco em **boas práticas, organização e clareza na implementação**.

A solução contempla a criação de uma **VPC customizada** e de um **cluster Amazon EKS funcional**, atendendo aos requisitos propostos no desafio técnico.

O projeto foi desenvolvido de forma incremental, priorizando simplicidade e entendimento do funcionamento dos serviços utilizados, sem adicionar complexidade desnecessária.

---

## Arquitetura da Solução

A arquitetura é composta pelos seguintes componentes:

- **VPC customizada**, responsável pela camada de rede
- **Subnets públicas e privadas**, distribuídas em múltiplas zonas de disponibilidade
- **NAT Gateway**, permitindo acesso à internet para recursos em subnets privadas
- **Cluster Amazon EKS**, responsável pelo gerenciamento do Kubernetes
- **Managed Node Group**, onde os pods do Kubernetes são executados

Os nós do cluster Kubernetes foram alocados em **subnets privadas**, seguindo uma abordagem mais segura, evitando exposição direta das instâncias à internet.

O acesso externo necessário (download de imagens, comunicação com serviços AWS e bootstrap do cluster) é realizado por meio do **NAT Gateway**, localizado em uma subnet pública.

---

## Diagrama da Arquitetura

![Diagrama da Arquitetura](diagrams/architecture.png)

## Decisões Técnicas

- **Terraform** foi utilizado para automatizar a criação da infraestrutura, garantindo reprodutibilidade, versionamento e facilidade de manutenção.
- Foram utilizados **módulos Terraform**, incluindo módulos públicos amplamente utilizados, para reduzir duplicação de código e seguir boas práticas da comunidade.
- O **Amazon EKS** foi escolhido por ser um serviço gerenciado de Kubernetes, reduzindo o esforço operacional relacionado ao control plane.
- Foi utilizado um **Managed Node Group**, permitindo que a AWS gerencie o ciclo de vida das instâncias (criação, escalabilidade e substituição).
- O endpoint do cluster foi mantido com **acesso público** para facilitar a validação do desafio via `kubectl`. Em um ambiente produtivo, esse acesso seria restrito ou privado.
- As **subnets foram corretamente tagueadas** (`kubernetes.io/cluster/*` e `kubernetes.io/role/*`) para garantir a integração adequada com o EKS, possibilitando a criação do Auto Scaling Group e de recursos internos do Kubernetes.

---

## Dificuldades Encontradas

Durante o desenvolvimento, alguns desafios contribuíram para o aprendizado do funcionamento do EKS:

- O **Node Group permaneceu em estado `CREATING`** devido à ausência das tags obrigatórias nas subnets. Após a inclusão dessas tags, o Auto Scaling Group foi criado corretamente e os nós passaram a se registrar no cluster.
- Foi necessário compreender a relação entre **subnets privadas, NAT Gateway e o bootstrap dos nós**, garantindo que o cluster se tornasse funcional.
- Ajustes na organização das variáveis e uso de `locals` foram realizados para simplificar a configuração e evitar inconsistências.

Esses pontos ajudaram a aprofundar o entendimento sobre os pré-requisitos e funcionamento interno do Amazon EKS.

---

## Pontos de Melhoria

Em um cenário real de produção, algumas melhorias poderiam ser aplicadas:

- Configuração de **backend remoto do Terraform** utilizando S3 e DynamoDB para controle de estado e locking.
- Implementação de **pipelines CI/CD** para validação automática do código Terraform.
- Inclusão de **observabilidade**, como métricas e logs (CloudWatch, Prometheus, Grafana).
- Uso de **endpoint privado do EKS**, com acesso via VPN ou bastion host.
- Separação mais granular da infraestrutura em camadas independentes (rede, cluster, serviços).

---

## Como Executar o Projeto

### 1. Clonar o repositório
```bash
git clone <url-do-repositorio>

2. Provisionar a VPC

cd vpc
terraform init
terraform apply -var-file=inventories/dev/terraform.tfvars

3. Provisionar o cluster EKS

cd ../infra
terraform init
terraform apply -var-file=inventories/dev/terraform.tfvars


4. Remover os recursos

terraform destroy -var-file=inventories/dev/terraform.tfvars
