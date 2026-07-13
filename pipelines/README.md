# Azure DevOps Pipeline Security Lab

Two pipelines demonstrate the difference between an insecure and a secure CI/CD process.

| | File |
|-|------|
| ❌ Insecure | `azure-pipelines-insecure.yml` |
| ✅ Secure | `azure-pipelines-secure.yml` |

## Insecure pipeline anti-patterns

- Secrets stored as plain-text pipeline variables (leaked into logs)
- No secret scanning, SAST, SCA, IaC, or container scanning
- Deploys straight to prod with no approvals or gates
- Service principal secret passed inline

## Secure pipeline features

- **Key Vault–backed variable group** (`devsecops-kv`) — no plain-text secrets
- **Workload Identity Federation / Managed Identity** service connection (no stored secret)
- **Security gates** that fail the build on:
  - leaked **secrets** (Gitleaks)
  - critical **vulnerabilities** (pip-audit / Trivy)
  - insecure **ARM/Bicep templates** (Checkov)
  - insecure **containers** (Trivy)
- **Environment approvals** on `production`
- **PR + branch validation** trigger
- **Artifact / image signing** (cosign)

## Demonstrating build failures

Introduce a problem, push, and watch the gate stop the build:

| Inject | Gate that fails |
|--------|-----------------|
| Add `AKIA...` key to a file | Gitleaks step |
| Add a CVE-laden dependency | pip-audit step |
| Set `allowBlobPublicAccess: true` | Checkov step |
| Use `python:3.7` base image | Trivy step |

## Required setup

See [`../docs/03-deployment-guide.md`](../docs/03-deployment-guide.md) for creating the service
connection, Key Vault variable group, and the `production` environment with approvals.
