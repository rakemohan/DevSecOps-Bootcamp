# Part 3 demo — Terraform using HashiCorp Vault for SHORT-LIVED AWS credentials.
#
# Instead of hard-coding AWS keys, Terraform asks Vault's AWS secrets engine for a
# temporary IAM user (e.g. 10-minute TTL). Even if leaked, the credential expires fast.
#
# Prereq: a Vault server with the AWS secrets engine + a role named "dev-role"
#         (see vault-dev.sh). Auth to Vault via VAULT_ADDR + VAULT_TOKEN env vars.

terraform {
  required_providers {
    aws   = { source = "hashicorp/aws", version = "~> 5.0" }
    vault = { source = "hashicorp/vault", version = "~> 4.0" }
    random = { source = "hashicorp/random", version = "~> 3.0" }
  }
}

provider "vault" {}   # reads VAULT_ADDR / VAULT_TOKEN

# Pull dynamic AWS credentials from Vault's AWS secrets engine.
data "vault_aws_access_credentials" "creds" {
  backend = "aws"
  role    = "dev-role"
  type    = "creds"
}

provider "aws" {
  region     = "us-east-1"
  access_key = data.vault_aws_access_credentials.creds.access_key
  secret_key = data.vault_aws_access_credentials.creds.secret_key
}

resource "random_id" "suffix" {
  byte_length = 4
}

resource "aws_s3_bucket" "demo" {
  bucket = "devsecops-vault-demo-${random_id.suffix.hex}"
}
