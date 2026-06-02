terraform {

  required_version = ">= 1.10"

  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {

    bucket = "tf-series-state-20260602082347880300000001"

    key = "app/terraform.tfstate"

    region = "ap-southeast-2"

    encrypt = true

    use_lockfile = true
  }
}

provider "aws" {
  region = "us-west-2"
}

resource "aws_s3_bucket" "app" {
  bucket_prefix = "tuan-app-"

  force_destroy = true
}