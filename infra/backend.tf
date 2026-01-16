terraform {
  backend "s3" {
    bucket  = "cloudscript-state-bucket-dev"
    key     = "terraform/states/eks/terraform.tfstate"
    region  = "us-east-1"

    encrypt = true
  }
}