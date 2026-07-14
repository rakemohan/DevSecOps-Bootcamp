# Part 3 demo — INSECURE Terraform (Checkov will FAIL this).
# WARNING: Deliberately misconfigured for teaching. Never apply this.
#
# The Terraform is syntactically valid and `terraform plan` succeeds — that's the trap.
# The bucket is effectively PUBLIC and UNENCRYPTED, which linting/plan won't catch.

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "logs" {
  bucket = "devsecops-demo-insecure-logs"
}

# [INSECURE] Public access is NOT blocked - anyone on the internet can read the objects.
resource "aws_s3_bucket_public_access_block" "logs" {
  bucket                  = aws_s3_bucket.logs.id
  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# [INSECURE] No encryption, no versioning, no access logging configured.
