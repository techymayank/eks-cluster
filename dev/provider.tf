terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.35"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.16.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = ">= 2.6.0"
    }
    kubectl = {
      source  = "gavinbunney/kubectl"
      version = "~> 1.14.0"
    }

  }

  required_version = ">= 1.2.0"

  backend "s3" {

    # #  access_key = var.aws_access_key
    # #  bucket = "${var.project_name}-tfstatess"
    # # bucket = "terraform-project-tfstatess"
    # key    = "vpc/terraform.tfstate"
    # region = "us-east-1"
    # encrypt = truesecret_key = var.aws_secret_key
  }
}

provider "aws" {
  region     = var.region
  # profile = var.aws_profile
  # access_key = var.access_key
  # secret_key = var.secret_key
}