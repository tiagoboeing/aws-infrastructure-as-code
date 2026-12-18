terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0" # aws_cognito_managed_login_branding requires v6+
    }
  }
}


provider "aws" {
  skip_credentials_validation = true
}
