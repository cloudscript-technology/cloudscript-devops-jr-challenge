terraform {
  backend "s3" {
    bucket = "tfstate-cloudscript-challenge"
    key    = "state/terraform.tfstate"
    region = "us-east-1"
  }
}
