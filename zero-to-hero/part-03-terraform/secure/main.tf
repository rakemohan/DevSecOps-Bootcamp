# Part 3 demo — SECURE Terraform (hardened so Checkov passes the key S3 checks).
# Same bucket, but locked down: no public access, encryption at rest, versioning,
# and access logging.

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
  bucket = "devsecops-demo-secure-logs"
}

# [OK] Block ALL public access.
resource "aws_s3_bucket_public_access_block" "logs" {
  bucket                  = aws_s3_bucket.logs.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# [OK] Encryption at rest.
resource "aws_s3_bucket_server_side_encryption_configuration" "logs" {
  bucket = aws_s3_bucket.logs.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "aws:kms"
    }
    bucket_key_enabled = true
  }
}

# [OK] Versioning (protects against accidental/malicious deletes).
resource "aws_s3_bucket_versioning" "logs" {
  bucket = aws_s3_bucket.logs.id
  versioning_configuration {
    status = "Enabled"
  }
}

# [OK] Access logging to a separate bucket.
resource "aws_s3_bucket" "log_target" {
  bucket = "devsecops-demo-secure-logs-access"
}

resource "aws_s3_bucket_logging" "logs" {
  bucket        = aws_s3_bucket.logs.id
  target_bucket = aws_s3_bucket.log_target.id
  target_prefix = "log/"
}
