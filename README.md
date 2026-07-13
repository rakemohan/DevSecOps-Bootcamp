# Azure DevSecOps Bootcamp 🛡️

A complete, hands-on, **end-to-end DevSecOps training program** built around **Azure**,
**Azure DevOps**, and predominantly **free / open-source** security tooling.

The program is designed for engineers, developers, DevOps engineers, security engineers,
architects, and technical product managers. It progresses from **beginner → advanced** and
provides a fully working learning environment with **intentionally vulnerable examples that
are secured step-by-step**.

> ⚠️ **Safety notice:** Everything under `vulnerable-examples/`, `app/vulnerable/`,
> `iac/**/insecure/`, and `containers/insecure/` is *deliberately insecure*. Never deploy it to
> a production subscription, never expose it to the internet, and only run it in a throwaway lab.

---

## 📚 What's inside

| Folder | Purpose |
| ------ | ------- |
| [`app/`](app/) | Vulnerable **and** secured Python application (10 vulnerability classes) |
| [`iac/`](iac/) | Insecure & secure **ARM** and **Bicep** templates + IaC scanning |
| [`containers/`](containers/) | Insecure & secure **Dockerfiles**, multi-stage distroless builds, image scanning |
| [`pipelines/`](pipelines/) | Insecure & secure **Azure DevOps YAML** pipelines with security gates |
| [`security/`](security/) | Git labs, secret-detection labs, Azure security controls, PR security |
| [`scripts/`](scripts/) | Helper scripts for setup, scanning, and cleanup |
| [`pre-commit/`](pre-commit/) | `pre-commit` framework config (gitleaks, detect-secrets, bandit, black, flake8) |
| [`docs/`](docs/) | Curriculum, deployment guide, access requirements, architecture diagrams |
| [`vulnerable-examples/`](vulnerable-examples/) | Standalone insecure snippets indexed for labs |
| [`secure-examples/`](secure-examples/) | Matching hardened snippets |
| [`capstone/`](capstone/) | Final capstone project + scoring rubric |

---

## 🗺️ Suggested learning path

1. Read the [Curriculum](docs/01-curriculum.md).
2. Complete the [Hands-on Deployment Guide](docs/03-deployment-guide.md) to stand up Azure + Azure DevOps.
3. Work module-by-module through `app` → `pre-commit` → `security` → `iac` → `containers` → `pipelines`.
4. Review the [Architecture Diagrams](docs/diagrams/).
5. Finish with the [Capstone Project](capstone/README.md).

---

## 🧰 Core toolchain (free / open-source first)

See the full [Tool Selection Matrix](docs/05-tool-selection.md). Highlights:

Gitleaks · TruffleHog · detect-secrets · pre-commit · Bandit · Semgrep · Checkov · Trivy ·
Terrascan · Microsoft Template Analyzer · Grype · Syft · OWASP Dependency-Check ·
Azure Policy · Microsoft Defender for Cloud.

---

## ⚡ Quick start (local, no Azure required)

```bash
# 1. Create a virtual environment
python -m venv .venv && . .venv/Scripts/activate   # Windows PowerShell: .venv\Scripts\Activate.ps1

# 2. Install app + security tooling
pip install -r app/requirements.txt
pip install pre-commit bandit checkov

# 3. Install the pre-commit hooks and run them
pre-commit install
pre-commit run --all-files

# 4. Scan the vulnerable app
bandit -r app/vulnerable

# 5. Scan IaC
checkov -d iac
```

You should see failures — that's the point. Then switch to the `secure/` counterparts and watch
them pass.

---

## 📈 DevSecOps maturity

This bootcamp maps every lab to a maturity stage. See
[`docs/diagrams/07-devsecops-maturity-model.md`](docs/diagrams/07-devsecops-maturity-model.md).

Happy (secure) shipping! 🚀
