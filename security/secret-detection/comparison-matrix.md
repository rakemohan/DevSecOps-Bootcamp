# Secret Detection — Comparison Matrix

| Capability | Gitleaks | TruffleHog | detect-secrets | GitGuardian CE |
|-----------|:--------:|:----------:|:--------------:|:--------------:|
| License / cost | MIT, free | AGPL, free | Apache-2.0, free | Free tier |
| Scans git **history** | ✅ | ✅ | ⚠️ (via hook) | ✅ |
| **Live** secret verification | ❌ | ✅ | ❌ | ✅ |
| Entropy detection | ✅ | ✅ | ✅ | ✅ |
| Baseline / allowlist workflow | ✅ (allowlist) | ⚠️ | ✅ (baseline) | ✅ |
| Pre-commit hook | ✅ | ✅ | ✅ | ✅ (ggshield) |
| CI/CD native | ✅ | ✅ | ✅ | ✅ |
| Custom regex rules | ✅ | ✅ | ✅ (plugins) | ✅ |
| SARIF output | ✅ | ✅ | ⚠️ | ✅ |
| Offline / air-gapped | ✅ | ✅ | ✅ | ❌ (SaaS) |
| Dashboard / reporting | ❌ | ❌ | ❌ | ✅ |
| Best for | Fast CI gate | Confirming exploitability | Baseline mgmt | Enterprise visibility |

## Recommendation for this bootcamp

- **Pre-commit:** `gitleaks` + `detect-secrets` (fast, offline, zero cost).
- **CI gate:** `gitleaks` (build-failing).
- **Incident triage:** `trufflehog` to confirm whether a leaked secret is still *live*.
- **Enterprise scale (optional):** GitGuardian CE for centralised dashboards.
