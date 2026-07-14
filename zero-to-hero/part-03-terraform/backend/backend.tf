# Part 3 demo — SECURE remote state backend.
#
# The Terraform STATE FILE stores everything Terraform manages, IN PLAINTEXT — including
# passwords, private keys, and other sensitive attributes. Two rules:
#   1. NEVER commit *.tfstate to Git  (see the repo .gitignore / gitignore.sample in Part 2).
#   2. Store state in an ENCRYPTED, access-controlled, locked REMOTE backend.
#
# This example uses an S3 backend with:
#   - encrypt = true            -> state encrypted at rest
#   - a DynamoDB table          -> state locking (prevents concurrent corruption)
# The bucket itself should have public access blocked + versioning (see secure/main.tf).

terraform {
  backend "s3" {
    bucket         = "devsecops-demo-tfstate"
    key            = "part3/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "devsecops-demo-tflock"
    # kms_key_id   = "arn:aws:kms:us-east-1:123456789012:key/xxxx"  # optional CMK
  }
}

# Marking outputs as sensitive keeps them out of CLI logs (they are still in state).
output "db_password" {
  value     = "example-not-a-real-secret"
  sensitive = true
}
