# Deployment & Usage Guide

This guide explains **how to run every demo in this course, in the right order,
and what you need installed for each**. The parts are designed to be followed
in sequence — each builds on the mindset (and sometimes the artifacts) of the
previous one — but every part is also self-contained so you can jump around.

> ⚠️ **Lab only.** Several demos are *deliberately insecure* for teaching.
> Never run them in production or against a real cloud account you care about.

---

## 1. Prerequisites overview

You do **not** need everything at once. Install per-part as you go. Here's the
full matrix so you can plan.

| Tool | Used in | Install |
|------|---------|---------|
| Git | 2, 7 | https://git-scm.com |
| Python 3.10+ & pip | 1, 3, 6, 8 | https://python.org |
| Node.js 20+ | 4, 7 | https://nodejs.org |
| Docker (Desktop) | 4, 6, 7 | https://docker.com |
| `pre-commit` | 2 | `pip install pre-commit` |
| `checkov` | 3, 7 | `pip install checkov` |
| Terraform | 3, 7 | https://terraform.io |
| HashiCorp Vault (dev) | 3, 5 | https://vaultproject.io |
| `kubectl` + a cluster (kind/minikube/EKS) | 5, 7 | https://kubernetes.io |
| Kyverno | 5 | `kubectl apply` (see Part 5) |
| `bandit`, `pip-audit` | 6, 8 | `pip install bandit pip-audit` |
| SonarQube (Docker) | 6 | `docker run sonarqube` |
| OWASP ZAP (Docker) | 6 | `docker run zaproxy` |
| Trivy | 7 | https://aquasecurity.github.io/trivy |
| AWS account + CLI | 7 | https://aws.amazon.com/cli |
| Argo CD | 7 | `kubectl apply` (see Part 7) |
| OpenAI API key (optional) | 8 | https://platform.openai.com |

**Quick base setup (covers Parts 1, 3, 6, 8):**

```bash
python -m pip install --upgrade pip
pip install pre-commit checkov bandit pip-audit
```

---

## 2. Recommended order & what each part delivers

The course follows the software lifecycle — **design → code → build → ship → run
→ automate → tie-it-together → augment with AI**.

| # | Part | You'll learn | Needs a cluster/cloud? |
|---|------|--------------|------------------------|
| 1 | Introduction & Threat Modeling | Think about threats *before* coding (STRIDE) | No |
| 2 | Git & GitHub | Stop secrets/bad code at commit & PR time | No |
| 3 | Terraform | Secure your infrastructure-as-code | No (Checkov is local) |
| 4 | Containers | Build minimal, non-root, hardened images | Docker only |
| 5 | Kubernetes | Runtime security: RBAC, policies, secrets | Yes (kind/minikube ok) |
| 6 | SAST / SCA / DAST | Scan code, deps, and the running app | Docker (for SonarQube/ZAP) |
| 7 | Capstone | Wire it ALL together, end to end | Yes (AWS/EKS for full run) |
| 8 | Agentic AI | Automate security with an AI agent, safely | No (offline by default) |

You can complete Parts 1–4, 6 (SCA/SAST), and 8 on a **laptop with no cloud**.
Parts 5 and 7 need a Kubernetes cluster (a local `kind`/`minikube` works for 5;
the full Part 7 uses AWS EKS but its manifests run on any cluster).

---

## 3. Step-by-step

### Part 1 — Threat Modeling
No install. Open [OWASP Threat Dragon](https://www.threatdragon.com/) (web or
desktop) and **Import** `part-01-introduction/threat-models/two-tier-web-app.json`.
Walk the STRIDE threats. Read the part README for the methodology.

### Part 2 — Git & GitHub
```bash
cd part-02-git-github
bash demo.sh                     # demonstrates the custom pre-commit secret hook
pre-commit install               # or use the framework config (.pre-commit-config.yaml)
```
The GitHub Actions workflows (`gitleaks.yml`, `dependabot.yml`, `CODEOWNERS`)
activate once these files live in a real repo's root.

### Part 3 — Terraform
```bash
cd part-03-terraform
python -m checkov.main -d insecure   # many failures (intentional)
python -m checkov.main -d secure     # passes the same checks
bash scan.sh                          # runs both
```
> Checkov on Python 3.14 reads `.tf` as cp1252 — keep `.tf` files ASCII-only.
The `vault/` demo needs Vault + Terraform installed (optional).

### Part 4 — Containers (needs Docker running)
```bash
cd part-04-containers
docker build -t demo:insecure -f insecure/Dockerfile app
docker build -t demo:secure   -f secure/Dockerfile   app
docker images demo             # compare sizes; secure is much smaller
bash run-hardened.sh
```

### Part 5 — Kubernetes (needs a cluster)
```bash
# Start a local cluster if you don't have one:
kind create cluster            # or: minikube start
cd part-05-kubernetes
kubectl apply -f 01-namespaces/
kubectl apply -f 02-rbac/
kubectl apply -f 03-network-policies/
# Kyverno policy demo:
kubectl apply -f https://github.com/kyverno/kyverno/releases/latest/download/install.yaml
kubectl apply -f 04-kyverno/disallow-latest-tag.yaml
kubectl apply -f 04-kyverno/test-latest.yaml     # should be BLOCKED
```
The `06-external-secrets/` demo needs the External Secrets Operator + Vault.

### Part 6 — SAST / SCA / DAST
```bash
cd part-06-sast-sca-dast
# SCA (no server needed):
pip install pip-audit && bash sca/run-sca.sh          # ~25 CVEs
# SAST (local, no server):
pip install bandit && bash sast/run-bandit.sh         # 5 findings
# SAST (SonarQube, needs Docker):
bash sast/run-sonarqube.sh
# DAST (needs Docker):
bash dast/run-zap.sh
```

### Part 7 — Capstone (full run needs AWS; manifests run on any cluster)
Order matters here:
```bash
cd part-07-capstone
# 1) Infra (optional full run):
cd terraform && terraform init && terraform apply && cd ..
aws eks update-kubeconfig --region us-east-1 --name devsecops-capstone
# 2) Replace REPLACE-OWNER / REPLACE-REPO placeholders in k8s/ and argocd/
# 3) CI: push to main -> .github/workflows/ci.yml scans, builds, pushes to GHCR
# 4) GitOps:
kubectl create namespace argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl apply -f argocd/application.yaml
kubectl get svc -n capstone frontend    # LoadBalancer EXTERNAL-IP = the app
```
**No AWS?** Skip Terraform and `kubectl apply -f k8s/` (namespace → secret →
postgres → backend → frontend) onto a local `kind` cluster; use a
`NodePort`/port-forward instead of the LoadBalancer.

### Part 8 — Agentic AI (offline by default)
```bash
cd part-08-agentic-ai
pip install -r agent/requirements.txt
# Point the agent at the Part 6 vulnerable app:
python -m agent.security_agent ../part-06-sast-sca-dast/app --sandbox ../..
# Optional real LLM:
pip install openai && export OPENAI_API_KEY=sk-...  # then re-run
```

---

## 4. Dependency graph between parts

Most parts are independent, but a few reference each other:

```
Part 6 (vulnerable Flask app) ──▶ Part 8 (agent scans that app)
Parts 2-6 (individual controls) ─▶ Part 7 (capstone applies them all)
Part 5 (K8s, secrets) ───────────▶ Part 7 (deploys onto K8s)
Part 3 (Terraform) ──────────────▶ Part 7 (provisions EKS)
Part 4 (hardened images) ────────▶ Part 7 (backend/frontend Dockerfiles)
```

So if you want the AI agent (Part 8) to find *real* results, keep Part 6 in
place. If you want the full capstone, do Parts 2–6 first for context.

---

## 5. Cleanup

```bash
# Docker demos:
docker rm -f sonarqube dvsc-demo-app 2>/dev/null
docker image prune -f
# Kubernetes:
kubectl delete -f part-05-kubernetes/ --recursive
kind delete cluster
# Capstone infra (careful - real money):
cd part-07-capstone/terraform && terraform destroy
```

---

## 6. Troubleshooting

| Symptom | Fix |
|---------|-----|
| Checkov crashes on `.tf` with a UnicodeDecodeError | Remove non-ASCII chars from the `.tf` file |
| `docker build` hangs / "cannot connect to daemon" | Start Docker Desktop |
| `pip-audit` resolution error | Ensure pinned versions in `requirements.txt` are compatible |
| Kyverno test not blocked | Wait for the Kyverno pods to be `Running` first |
| Agent "escapes sandbox" error | Pass a `--sandbox` root that contains your target |
| Agent uses MockPlanner unexpectedly | `OPENAI_API_KEY` not set, or `openai` not installed |

---

Happy (secure) shipping. Start at [Part 1](part-01-introduction/) or jump to the
[course overview](README.md).
