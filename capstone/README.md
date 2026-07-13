# 16 — Capstone Project: Secure the Repo End-to-End

You inherit an **insecure repository** (this bootcamp's `*/insecure/`, `app/vulnerable/`, and
`azure-pipelines-insecure.yml`). Your mission: transform it into a secure, governed, deployable
system — applying everything from Days 1–5.

**Time:** 3 hours · **Format:** individual or pairs · **Pass mark:** 70 / 100

---

## Scenario

"Contoso Payments" has a Python service with hardcoded secrets, SQL/command injection, an insecure
Docker image, public-by-default infrastructure, and a pipeline that deploys straight to prod with
no checks. Secure it before the next release.

---

## Required tasks

1. **Discover** — inventory vulnerabilities using Gitleaks, Bandit, pip-audit, Checkov, Trivy.
   Produce a findings report (`capstone/findings.md`).
2. **Remediate the app** — fix all 10 vulnerability classes; `bandit -r` clean; tests pass.
3. **Secure secrets** — move every secret to Key Vault; rotate the leaked ones; purge from git
   history.
4. **Secure IaC** — harden the ARM/Bicep templates; `checkov -d iac` passes.
5. **Secure the container** — distroless, non-root, multi-stage, no baked secret; Trivy shows no
   CRITICAL; generate an SBOM and sign the image.
6. **Build a secure pipeline** — implement all security gates that fail on real risks; use a
   managed-identity service connection and Key Vault variable group.
7. **Implement governance** — branch policy (2 reviewers + code owners + build validation),
   signed commits, and an Azure Policy deny rule.
8. **Deploy securely** — deploy the secure stack to Azure via the gated pipeline with an
   environment approval.
9. **Prove it** — demonstrate at least one build failing on an injected secret/CVE/insecure
   template, then passing after the fix.

---

## Deliverables

- Secured repository (PR from `insecure` → `main`, all gates green).
- `capstone/findings.md` (before) and `capstone/remediation.md` (after).
- Screenshot/log of a security gate failing then passing.
- Deployed Azure resources in your lab resource group.

---

## Scoring rubric (100 points)

| Area | Criteria | Points |
|------|----------|:------:|
| Discovery | Complete, accurate findings report | 10 |
| App remediation | All 10 vuln classes fixed; Bandit clean; tests pass | 20 |
| Secret management | Key Vault + rotation + history purge | 10 |
| IaC security | Checkov/Trivy pass on all templates | 10 |
| Container security | Distroless, non-root, no CRITICAL, SBOM + signed | 15 |
| Pipeline security | All gates present and build-failing; MI + Key Vault | 15 |
| Governance | Branch policy, code owners, signed commits, Azure Policy | 10 |
| Secure deployment | Gated deploy with approval succeeds | 5 |
| Evidence | Demonstrated fail→pass on an injected risk | 5 |

**Grades:** 90–100 Expert · 80–89 Advanced · 70–79 Proficient · < 70 Revisit modules.

---

## Expected outcome

A learner who passes can independently take an insecure codebase and deliver a signed, scanned,
policy-governed, monitored deployment on Azure — the core competency of an enterprise DevSecOps
engineer.
