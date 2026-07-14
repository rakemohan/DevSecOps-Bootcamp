#!/usr/bin/env bash
#
# Part 3 demo — spin up a local DEV Vault and configure the AWS secrets engine so
# Vault can mint short-lived AWS IAM users. FOR LEARNING ONLY (dev mode has no TLS,
# stores everything in memory, and auto-unseals). Never use dev mode in production.
#
# Requires: vault binary, and AWS admin credentials that Vault will use to create users.
set -euo pipefail

# 1. Start a dev server (run this in its own terminal):
#    vault server -dev
# It prints a Root Token and VAULT_ADDR (http://127.0.0.1:8200). Export them:
export VAULT_ADDR="${VAULT_ADDR:-http://127.0.0.1:8200}"
: "${VAULT_TOKEN:?export VAULT_TOKEN=<root token from 'vault server -dev'>}"

# 2. Enable the AWS secrets engine.
vault secrets enable -path=aws aws

# 3. Give Vault the parent AWS credentials it will use to create temporary users.
vault write aws/config/root \
  access_key="${AWS_ACCESS_KEY_ID:?set AWS_ACCESS_KEY_ID}" \
  secret_key="${AWS_SECRET_ACCESS_KEY:?set AWS_SECRET_ACCESS_KEY}" \
  region=us-east-1

# 4. Define a role that maps to an AWS policy; issued creds are short-lived.
vault write aws/roles/dev-role \
  credential_type=iam_user \
  policy_document=-<<'EOF'
{
  "Version": "2012-10-17",
  "Statement": [{ "Effect": "Allow", "Action": "s3:*", "Resource": "*" }]
}
EOF

# 5. Keep issued credentials short (e.g. 10 minutes).
vault write aws/config/lease lease=10m lease_max=1h

echo "Vault AWS secrets engine ready. Test with:"
echo "  vault read aws/creds/dev-role"
echo "Then run Terraform (main.tf) which reads these creds automatically."
