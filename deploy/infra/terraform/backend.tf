terraform {
  backend "s3" {
    bucket         = "bureau-terraform-state-bucket"
    key            = "env/dev/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-lock"
    encrypt        = true
    profile        = "akansh070"
  }
}

provider "aws" {
  region  = var.aws_region
  profile = "akansh070"
}
