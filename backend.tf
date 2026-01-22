# Caso queiramos armazenar o terraform state na nuvem, descomente a linha abaixo (Lembre-se de armazenar valores como variáveis de ambiente, não no código, aqui está apenas como exemplo):
# terraform {
#   backend "s3" {
#     bucket = "cloudscript-devops-jr-challenge" (Bucket precisa estar criado na AWS)
#     key    = "terraform.tfstate" (Arquivo terraform.tfstate, como vai ficar criado dentro do bucket)
#     region = "us-east-1"
#   }
# }