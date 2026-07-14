# DevSecOps Zero to Hero — Hands-on Course

Demos, notes, and examples built by following the **DevSecOps Zero to Hero** video series
by Abhishek Veeramalla.

- 📺 Video: <https://www.youtube.com/watch?v=g85PQvDI8Cc>
- This folder rebuilds the demos from each part so you can run them yourself.

> ⚠️ Some examples are **deliberately insecure** for teaching. Only run them in a throwaway lab —
> never in production or against a real cloud subscription.

## Course map

| Part | Topic | Status | Folder |
| ---- | ----- | ------ | ------ |
| 1 | Introduction to DevSecOps + Threat Modeling (OWASP Threat Dragon) | ✅ Ready | [`part-01-introduction/`](part-01-introduction/) |
| 2 | DevSecOps with Git & GitHub (pre-commit hooks, secret scanning, RBAC) | ✅ Ready | [`part-02-git-github/`](part-02-git-github/) |
| 3 | DevSecOps for Terraform (state security, Checkov, Vault) | ✅ Ready | [`part-03-terraform/`](part-03-terraform/) |
| 4 | Container security (non-root, distroless, multi-stage, Trivy) | ✅ Ready | [`part-04-containers/`](part-04-containers/) |
| 5 | Kubernetes security (namespaces, RBAC, network policies, Kyverno, secrets) | ✅ Ready | [`part-05-kubernetes/`](part-05-kubernetes/) |
| 6 | SAST, SCA & DAST (Bandit/SonarQube, pip-audit, OWASP ZAP) | ✅ Ready | [`part-06-sast-sca-dast/`](part-06-sast-sca-dast/) |
| 7 | Capstone: three-tier app end-to-end DevSecOps | ✅ Ready | [`part-07-capstone/`](part-07-capstone/) |
| 8 | Agentic AI for DevSecOps (+ securing the agent) | ✅ Ready | [`part-08-agentic-ai/`](part-08-agentic-ai/) |

📖 **New here?** Read the [**DEPLOYMENT & USAGE GUIDE**](DEPLOYMENT.md) first — it lists
every dependency and walks through the parts in the right order.

## Core idea

> **DevSecOps = DevOps with a security mindset.** Every DevOps activity (Git, IaC, scripting,
> containers, Kubernetes, CI/CD) gets a security control applied as early as possible — the
> **shift-left** principle.

Start with [Part 1](part-01-introduction/).
