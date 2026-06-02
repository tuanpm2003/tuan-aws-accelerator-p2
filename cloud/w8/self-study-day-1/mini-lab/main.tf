terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-southeast-1"
}

# resource "aws_s3_bucket" "first" {
#   bucket_prefix = "tf-series-bai2-"

#   force_destroy = true

#   tags = {
#     Project = "tf-series"
#     Bai     = "02"
#   }

# }
# output "bucket_name" {
#   value = aws_s3_bucket.first.id
# }

# output "bucket_arn" {
#   value = aws_s3_bucket.first.arn
# }

///////////////////////////

resource "aws_s3_bucket" "state" {
  bucket_prefix = "tf-series-state-"
  force_destroy = true # only to clean up the lab; do NOT enable in production
}

resource "aws_s3_bucket_versioning" "state" {
  bucket = aws_s3_bucket.state.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "state" {
  bucket = aws_s3_bucket.state.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "state" {
  bucket                  = aws_s3_bucket.state.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}