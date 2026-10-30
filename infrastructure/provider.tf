provider "aws" {
  region = "eu-central-1"
}

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {
   bucket = "s3-bucket-state-projects"
    key    = "jenkins"
    encrypt = true
    region = "eu-central-1"
  }
}

