terraform {
  required_version = ">= 1.3.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      # you may pin a version as desired, e.g. "~> 5.0"
      version = ">= 4.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}
