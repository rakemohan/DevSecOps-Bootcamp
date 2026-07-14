# Part 2 — DevSecOps with Git & GitHub

> Based on **Episode 2** of the *DevSecOps Zero to Hero* series.
> Covers the **10 most common ways** enterprises secure Git, with runnable demos.

Git never forgets — a secret committed once lives in history forever, and anyone with repo
access can dig it out. This part hardens Git both **locally** (before code leaves the laptop) and
on **GitHub** (server-side safety nets).

---

## The 10 controls

| # | Control | Where | File in this folder |
| - | ------- | ----- | ------------------- |
| 1 | `.gitignore` | local | [`gitignore.sample`](gitignore.sample) |
| 2 | Pre-commit hook (custom script) | local | [`hooks/pre-commit`](hooks/pre-commit) |
| 3 | Pre-commit **framework** (GitLeaks) | local | [`.pre-commit-config.yaml`](.pre-commit-config.yaml) |
| 4 | Repository history scanning | local/CI | GitLeaks CLI (below) |
| 5 | GitLeaks in **GitHub Actions** | server | [`.github/workflows/gitleaks.yml`](.github/workflows/gitleaks.yml) |
| 6 | Branch protection rules | server | GitHub settings (below) |
| 7 | RBAC (collaborator roles) | server | GitHub settings (below) |
| 8 | Mandatory reviews | server | GitHub settings (below) |
| 9 | `CODEOWNERS` | server | [`CODEOWNERS.sample`](CODEOWNERS.sample) |
| 10 | Dependabot | server | [`.github/dependabot.yml`](.github/dependabot.yml) |

> 🧠 Layering matters: local controls are *advisory* (a developer can skip them), so #5–#10 on
> the server are the **enforced** safety net.

---

## Quick demo (controls #2, #3, #4)

### A. Custom hook — one command
```bash
bash demo.sh
```
This spins up a throwaway repo, installs [`hooks/pre-commit`](hooks/pre-commit), then shows a
commit **blocked** because it contains an AWS key, and a clean commit **allowed**. (Verified ✅)

To use the hook in a real repo:
```bash
cp hooks/pre-commit .git/hooks/pre-commit
chmod +x .git/hooks/pre-commit
```

The hook greps the **staged diff** for secret keywords (`secret`, `password`, `api_key`,
`aws_secret_access_key`, `token`, `private key`, …) and exits non-zero to block the commit.
Its limit: you must hand-code every pattern — which is why control #3 exists.

### B. Pre-commit framework + GitLeaks (the scalable version)
```bash
pip install pre-commit            # or: brew install pre-commit
# with .pre-commit-config.yaml in the repo:
pre-commit install                # writes .git/hooks/pre-commit for you
# test it:
echo 'aws_secret_access_key = AKIAIOSFODNN7EXAMPLE' > secrets.env
git add secrets.env && git commit -m "oops"   # GitLeaks blocks it
```
GitLeaks ships hundreds of secret detectors and works across all your repos with one config.

### C. Scan existing history (control #4)
A revert doesn't help — the secret is still in an old commit. Scan the **whole history**:
```bash
gitleaks detect -v          # scans every commit in the current repo
```
Run it periodically (e.g. a cron job that clones each repo and runs `gitleaks detect`).

---

## Server-side controls (GitHub UI + files)

### #5 GitLeaks in CI
Copy [`.github/workflows/gitleaks.yml`](.github/workflows/gitleaks.yml) to your **repo root**
`.github/workflows/`. It runs on every push/PR and fails the check if a secret is found — so a
developer who skipped local hooks still can't merge a secret.

### #6 Branch protection
`Settings → Branches → Add branch ruleset` → target the `main` branch (and patterns like
`release/*`, `feature/*`) → enable **Require a pull request before merging**. Direct pushes to
`main` are now rejected.

### #7 RBAC
`Settings → Collaborators` (or org settings): grant **Read** (QA), **Write** (developers),
**Admin** (DevOps) per person/team — least privilege.

### #8 Mandatory reviews
In the same branch ruleset, set **Required approvals = 2** (or your number). PRs merge only after
the required approvals **and** passing CI checks.

### #9 CODEOWNERS
Enable **Require review from Code Owners**, then add a [`CODEOWNERS`](CODEOWNERS.sample) file at
the repo root listing who owns which paths. GitHub auto-requests their review on matching PRs.

### #10 Dependabot
Copy [`.github/dependabot.yml`](.github/dependabot.yml) to your repo root `.github/`. It watches
your manifests (`requirements.txt`, `go.mod`, `pom.xml`, `package.json`, Docker images…),
compares versions to the vulnerability database, and opens (optionally auto-merges) fix PRs
within minutes of a CVE.

---

## Exercises
1. Add a `token` and a `BEGIN RSA PRIVATE KEY` line — confirm both the custom hook and GitLeaks
   block them.
2. Enable branch protection on a test repo and try `git push` to `main` — watch it get rejected.
3. Add a deliberately old vulnerable dependency and watch Dependabot open a PR.

## Key takeaways
- Secure Git **locally first** (shift-left), then **enforce on the server**.
- Git history is permanent — scan it, don't just revert.
- Free/open-source tooling (GitLeaks, pre-commit, Dependabot) covers most of this.

➡️ Next: **Part 3 — DevSecOps for Terraform**.
