# Infrastructure as Code (IaC) Security Lab

Scan **insecure** templates, understand the findings, then diff against the **secure**
counterparts.

## Templates

| Type | Insecure | Secure |
|------|----------|--------|
| ARM  | `arm/insecure/storage-and-network.json` | `arm/secure/storage-and-network.json` |
| Bicep| `bicep/insecure/main.bicep` | `bicep/secure/main.bicep` |

## Vulnerabilities demonstrated

- Public storage accounts (`allowBlobPublicAccess: true`)
- Open NSGs (SSH/RDP from `*`)
- Public databases (`publicNetworkAccess: Enabled`, firewall `0.0.0.0–255.255.255.255`)
- Missing TLS / weak TLS (`TLS1_0`, `supportsHttpsTrafficOnly: false`)
- Missing encryption
- Public IP exposure
- Disabled diagnostics (no audit logging)
- Weak access policies / hardcoded admin password

## Scanning tools (free / open source)

```bash
# Checkov
checkov -d iac

# Trivy (config scanning)
trivy config iac

# Terrascan
terrascan scan -i arm -d iac/arm/insecure
terrascan scan -i bicep -d iac/bicep/insecure   # via converted ARM if needed

# Microsoft Template Analyzer (ARM/Bicep)
TemplateAnalyzer analyze-template iac/arm/insecure/storage-and-network.json
```

## Expected outcome

Each insecure template should produce **multiple failed checks**; each secure template should
pass. Learners map every finding to its remediation and understand *why* the default is unsafe.

See [`../docs/04-access-requirements.md`](../docs/04-access-requirements.md) for the roles needed
to deploy these templates.
