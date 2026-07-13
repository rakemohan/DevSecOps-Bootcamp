# Secret Detection Lab

Detect secrets before (and after) they reach your repository using free / open-source tools.

## Tools covered

| Tool | Type | License | Best at |
|------|------|---------|---------|
| **Gitleaks** | Regex + entropy | MIT (free) | Fast CI + pre-commit scanning, git history |
| **TruffleHog** | Regex + **live verification** | AGPL (free) | Verifying whether a found secret is *active* |
| **detect-secrets** | Plugins + baseline | Apache-2.0 (free) | Baseline workflow, low false positives |
| **GitGuardian CE** | SaaS/CLI (`ggshield`) | Free tier | Managed dashboards, policy at scale |

## Installation

```bash
# Gitleaks
winget install gitleaks            # or: brew install gitleaks
# TruffleHog
pip install trufflehog3            # or the Go binary
# detect-secrets
pip install detect-secrets
# GitGuardian (optional, free tier)
pip install ggshield
```

## Sample findings & remediation

Scan the vulnerable app (it contains an AWS key and a Stripe secret on purpose):

```bash
gitleaks detect --source . --config security/secret-detection/.gitleaks.toml -v
trufflehog3 --no-history .
detect-secrets scan > .secrets.baseline
```

Expected finding:
```
Finding:     AWS_API_KEY = "AKIAIOSFODNN7EXAMPLE"
File:        app/vulnerable/app.py
Rule:        aws-access-key
```

**Remediation:** rotate the key, remove it from source, load from Key Vault/env, purge from
history with `git filter-repo`, and add the pre-commit hook so it can't recur.

## Pipeline integration

The secure Azure DevOps pipeline runs Gitleaks as a **build-failing gate** — see
`../../pipelines/azure-pipelines-secure.yml`.

## Comparison matrix

See [`comparison-matrix.md`](comparison-matrix.md).
