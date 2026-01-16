terraform {
  backend "s3" {
    bucket  = "cloudscript-state-bucket-dev"
    key     = "terraform/states/vpc/terraform.tfstate"
    region  = "us-east-1"

    encrypt = true
  }
}