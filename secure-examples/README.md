# Secure Examples — Index

Hardened counterparts to every item in [`../vulnerable-examples/`](../vulnerable-examples/).
Use these as the "known-good" reference when remediating.

| Area | Secure reference | Key hardening |
|------|------------------|---------------|
| Application | `app/secure/app.py` | env/Key Vault secrets, parameterised SQL, no shell, SHA-256, safe deserialization, input validation, TLS on, debug off |
| Dependencies | `app/requirements.txt` (update `requests`) | pin to patched versions; `pip-audit` clean |
| ARM | `iac/arm/secure/storage-and-network.json` | private storage, TLS1.2, encryption, deny NSG, private SQL |
| Bicep | `iac/bicep/secure/main.bicep` | private storage, deny-all NSG, diagnostics enabled |
| Container | `containers/secure/Dockerfile` | distroless, non-root, multi-stage, no baked secrets |
| Pipeline | `pipelines/azure-pipelines-secure.yml` | Key Vault, managed identity, failing security gates, approvals |
| Git / PR | `security/pr-security/`, `.azuredevops/CODEOWNERS` | branch policy, reviewers, signed commits |
| Azure controls | `security/azure-controls/` | Azure Policy deny, Key Vault, Managed Identity, Private Endpoints |

Each row's README explains *why* the change closes the corresponding vulnerability.
