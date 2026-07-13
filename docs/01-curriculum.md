# 01 — DevSecOps Bootcamp Curriculum

A **5-day** (can be split into 10 half-days) instructor-led program progressing from beginner
DevOps fundamentals to advanced DevSecOps on Azure. Each module lists learning objectives, the
theory/lab/demo split, prerequisites, and expected outcomes.

**Format per day:** ~2h theory · ~4h hands-on labs · ~1h demo/review
**Audience:** engineers, developers, DevOps, security engineers, architects, technical PMs
**Environment:** Azure free tier + free/open-source tools (see `05-tool-selection.md`)

---

## Day 0 — Prerequisites & environment setup (self-paced, ~2h)

- Azure free account, Azure DevOps org, Git, Python, Docker, VS Code.
- Follow [`03-deployment-guide.md`](03-deployment-guide.md).
- **Outcome:** working lab environment; repo cloned; tools installed.

---

## Day 1 — DevOps & Secure SDLC foundations

| Module | Objectives | Theory | Lab | Demo |
|--------|-----------|:-----:|:---:|:----:|
| 1.1 DevOps fundamentals | CI/CD, version control, IaC, automation | 60m | 45m | 15m |
| 1.2 Secure SDLC & DevSecOps principles | Shift Left, security as a shared responsibility | 60m | 30m | 15m |
| 1.3 Git & Azure Repos | Branching, PRs, history | 30m | 60m | 15m |
| 1.4 Git security labs | Secrets in history, force push, branch protection | 30m | 90m | 30m |

- **Prereqs:** Day 0. **Labs:** `security/git-labs/`.
- **Outcome:** learners run a basic pipeline and remediate a leaked secret in git history.

---

## Day 2 — Shift Left: secrets, pre-commit & SAST

| Module | Objectives | Theory | Lab | Demo |
|--------|-----------|:-----:|:---:|:----:|
| 2.1 Secret management | Why secrets never belong in code; Key Vault | 45m | 30m | 15m |
| 2.2 Secret detection | Gitleaks, TruffleHog, detect-secrets | 45m | 90m | 20m |
| 2.3 Pre-commit security | pre-commit, bandit, black, flake8 | 30m | 60m | 15m |
| 2.4 Vulnerable app SAST | 10 vulnerability classes; detect & remediate | 45m | 90m | 20m |

- **Prereqs:** Day 1. **Labs:** `security/secret-detection/`, `pre-commit/`, `app/`.
- **Outcome:** working local hooks; learners fix all 10 app vulnerabilities and pass Bandit.

---

## Day 3 — Infrastructure & Policy as Code security

| Module | Objectives | Theory | Lab | Demo |
|--------|-----------|:-----:|:---:|:----:|
| 3.1 IaC with ARM & Bicep | Templates, parameters, deployment | 45m | 60m | 15m |
| 3.2 IaC security scanning | Checkov, Trivy, Terrascan, Template Analyzer | 45m | 90m | 20m |
| 3.3 Policy as Code | Azure Policy deny/audit; governance | 45m | 60m | 20m |
| 3.4 Azure security controls | RBAC, Managed Identity, Key Vault, Private Endpoints | 45m | 60m | 20m |

- **Prereqs:** Day 2. **Labs:** `iac/`, `security/azure-controls/`.
- **Outcome:** learners scan and harden insecure ARM/Bicep and author an Azure Policy deny rule.

---

## Day 4 — Container & supply-chain security

| Module | Objectives | Theory | Lab | Demo |
|--------|-----------|:-----:|:---:|:----:|
| 4.1 Container fundamentals | Images, layers, registries (ACR) | 30m | 45m | 15m |
| 4.2 Container security | Root, secrets, base images, distroless, non-root | 60m | 90m | 20m |
| 4.3 Image scanning | Trivy, Grype, Docker Scout | 30m | 60m | 15m |
| 4.4 Supply chain security | SBOM (Syft), image signing (cosign), Defender for Containers | 45m | 60m | 20m |

- **Prereqs:** Day 3. **Labs:** `containers/`.
- **Outcome:** learners build a signed, distroless, non-root image with an SBOM and no CRITICALs.

---

## Day 5 — Secure pipelines, governance & capstone

| Module | Objectives | Theory | Lab | Demo |
|--------|-----------|:-----:|:---:|:----:|
| 5.1 Azure DevOps pipeline security | Insecure vs secure YAML; security gates | 60m | 90m | 20m |
| 5.2 Pull request security | Branch policy, reviewers, code owners, signed commits | 30m | 45m | 15m |
| 5.3 Continuous & runtime security | Defender for Cloud/DevOps, Azure Monitor | 45m | 45m | 20m |
| 5.4 **Capstone** | Secure an insecure repo end-to-end | — | 180m | 30m |

- **Prereqs:** Days 1–4. **Labs:** `pipelines/`, `security/pr-security/`, `capstone/`.
- **Outcome:** learners deliver a fully secured repo + gated pipeline deployed to Azure.

---

## Overall expected outcomes

By completion learners can:
1. Explain DevSecOps, Shift Left, Security/Policy as Code.
2. Detect & remediate secrets, SAST, SCA, IaC, and container vulnerabilities.
3. Build a security-gated Azure DevOps pipeline that fails on real risks.
4. Apply Azure-native controls (Policy, RBAC, Managed Identity, Key Vault, Defender).
5. Complete the capstone to a passing score (see `../capstone/README.md`).
