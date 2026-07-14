# Part 7 — Capstone: End-to-End DevSecOps

This ties every prior part together into one real-world workflow: taking a
**3-tier application** from source code to a **secured, GitOps-deployed**
service on Kubernetes — exactly what a DevSecOps engineer does day to day.

## The application (a blogging site)

| Tier | Tech | Folder |
|------|------|--------|
| Frontend | Static UI served by **Nginx** (reverse-proxies `/api`) | `app/frontend/` |
| Backend | **Node.js + Express** REST API | `app/backend/` |
| Database | **Postgres** | `k8s/02-postgres.yaml` |

Request flow: `User → LoadBalancer → Nginx (frontend) → Express (backend) → Postgres`.

## Architecture

```
 Developer ── push ──> GitHub ──> GitHub Actions CI
                                    │  secret-scan (gitleaks)   [Part 2]
                                    │  SCA (npm audit)          [Part 6]
                                    │  IaC scan (Checkov)       [Parts 3&5]
                                    │  build + Trivy image scan [Parts 4&6]
                                    │  push images -> GHCR
                                    └─ bump image tag in k8s/ manifests
                                            │
                                        Argo CD (GitOps) ── syncs ──> EKS cluster
                                                                        (Terraform) [Part 3]
                                                                        namespace, RBAC,
                                                                        secrets       [Part 5]
```

## What's here

```
part-07-capstone/
├── app/
│   ├── backend/      Express API + hardened multi-stage Dockerfile (distroless)
│   └── frontend/     index.html + nginx.conf (+ security headers) + Dockerfile
├── terraform/        VPC + EKS (auto mode) via community modules, S3 backend
├── k8s/              namespace, db secret, postgres, backend, frontend manifests
├── .github/workflows/ci.yml   full DevSecOps pipeline
└── argocd/           Argo CD Application (GitOps auto-sync)
```

Every manifest applies the hardening from earlier parts: non-root users,
dropped capabilities, `readOnlyRootFilesystem`, resource limits, secrets by
reference, and security headers on the frontend.

---

## Run it end to end

### 1. Provision infrastructure (Part 3 skills)

```bash
cd terraform
# set your S3 state bucket in main.tf first
terraform init
terraform apply
aws eks update-kubeconfig --region us-east-1 --name devsecops-capstone
```

### 2. Wire up the pipeline

- Replace `REPLACE-OWNER` / `REPLACE-REPO` in `k8s/*.yaml` and
  `argocd/application.yaml` with your GitHub org/repo.
- Push to `main`. GitHub Actions will scan, build, Trivy-scan, and push images
  to GHCR, then commit updated image tags back to `k8s/`.

### 3. Install Argo CD and register the app (GitOps)

```bash
kubectl create namespace argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl apply -f argocd/application.yaml
```

Argo CD watches `k8s/` and auto-syncs. When CI commits a new image tag,
Argo CD rolls it out — no manual `kubectl apply`.

### 4. Reach the app

```bash
kubectl get svc -n capstone frontend   # note the LoadBalancer EXTERNAL-IP
```

---

## How each part shows up here

| Part | Applied in the capstone |
|------|-------------------------|
| 1 — Threat modeling | Identify trust boundaries (User→Nginx→API→DB) before building |
| 2 — Git & GitHub | gitleaks secret-scan job, CODEOWNERS, branch protection |
| 3 — Terraform | `terraform/` provisions VPC + EKS; remote encrypted state |
| 4 — Containers | Multi-stage distroless backend, non-root Nginx frontend |
| 5 — Kubernetes | Namespace, secrets, non-root pods, dropped capabilities |
| 6 — SAST/SCA/DAST | `npm audit`, Trivy image scan, Checkov IaC scan in CI |

## Exercises

1. Flip Trivy's `exit-code` to `1` and Checkov's `soft_fail` to `false` — make
   the pipeline actually block on High/Critical findings, then fix them.
2. Replace the demo `db-credentials` Secret with External Secrets Operator +
   Vault (Part 5) so no secret material lives in Git.
3. Add a DAST stage (Part 6 ZAP baseline) against the deployed frontend URL.
4. Add NetworkPolicies (Part 5) so only the backend can reach Postgres.

## Key takeaways

- DevSecOps = **automating security into every stage**, not a final gate.
- **GitOps** (Argo CD) makes the cluster state match Git — auditable and reversible.
- The same handful of controls (scan, harden, least-privilege, no secrets in Git)
  repeat at every layer: code, deps, image, IaC, and runtime.

**Back to:** [Course overview](../README.md)
