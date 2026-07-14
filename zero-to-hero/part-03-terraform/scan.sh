#!/usr/bin/env bash
# Part 3 demo — run Checkov against the insecure and secure Terraform.
# Expect: insecure/ FAILS several S3 checks; secure/ passes them.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"

echo "=================================================="
echo " Checkov on INSECURE Terraform (expect FAILURES)"
echo "=================================================="
checkov -d "$HERE/insecure" --compact

echo ""
echo "=================================================="
echo " Checkov on SECURE Terraform (expect PASSES)"
echo "=================================================="
checkov -d "$HERE/secure" --compact
