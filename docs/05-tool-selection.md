# 05 — Tool Selection Criteria & Matrix

Tools are chosen to be **free, open-source, enterprise-ready, Azure-compatible, and easy to
demonstrate**. Paid Azure services are used only where a free tier or trial exists.

## Selection criteria

| Criterion | Why it matters |
|-----------|----------------|
| Free | Learners can reproduce every lab at zero cost |
| Open source | Auditable, no vendor lock-in, community support |
| Enterprise ready | Scales to Fortune-500 / Microsoft-internal use |
| Azure compatible | Integrates with Azure DevOps pipelines & Azure resources |
| Easy to demonstrate | Fast feedback loop in a classroom setting |

## Matrix

| Tool | Category | License | Cost | Azure DevOps integration |
|------|----------|---------|:----:|--------------------------|
| **Gitleaks** | Secret detection | MIT | Free | Docker task / CLI |
| **TruffleHog** | Secret detection (live verify) | AGPL | Free | CLI |
| **detect-secrets** | Secret detection (baseline) | Apache-2.0 | Free | pre-commit / CLI |
| **pre-commit** | Local gate framework | MIT | Free | Local + CI |
| **Bandit** | Python SAST | Apache-2.0 | Free | CLI, SARIF |
| **Semgrep** | Multi-language SAST | LGPL/OSS | Free tier | CLI, SARIF |
| **OWASP Dependency-Check** | SCA | Apache-2.0 | Free | CLI/plugin |
| **pip-audit** | Python SCA | Apache-2.0 | Free | CLI |
| **Checkov** | IaC scanning | Apache-2.0 | Free | CLI, SARIF |
| **Trivy** | IaC + container + SBOM | Apache-2.0 | Free | Docker task |
| **Terrascan** | IaC scanning | Apache-2.0 | Free | CLI |
| **MS Template Analyzer** | ARM/Bicep scanning | MIT | Free | CLI |
| **Grype** | Container CVE scan | Apache-2.0 | Free | CLI |
| **Syft** | SBOM generation | Apache-2.0 | Free | CLI |
| **Docker Scout** | Container CVE scan | Proprietary | Free tier | CLI |
| **cosign (Sigstore)** | Image/artifact signing | Apache-2.0 | Free | CLI |
| **Azure Policy** | Policy as Code | Azure | Free | Native |
| **Defender for Cloud** | CSPM/CWPP | Azure | Free CSPM / paid CWPP (trial) | Native |
| **Azure Key Vault** | Secret management | Azure | ~Free tier | Native |

## Recommended default stack

- **Local:** pre-commit (gitleaks + detect-secrets + bandit + black + flake8)
- **CI SAST/SCA:** Bandit + Semgrep + pip-audit / OWASP Dependency-Check
- **IaC:** Checkov (primary) + Trivy config
- **Containers:** Trivy (primary) + Grype + Syft (SBOM) + cosign (signing)
- **Azure:** Azure Policy + Key Vault + Managed Identity + Defender for Cloud (free CSPM)
