terraform {
  required_version = ">= 1.11"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Bootstrap uses local state on purpose: it creates the bucket that
  # every other stack uses as its remote backend.
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project   = "petclinic"
      ManagedBy = "terraform"
    }
  }
}
