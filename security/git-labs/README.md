# Git Security Lab

Hands-on demonstrations of how source-control mistakes become security incidents, how to detect
them, and how to remediate them.

> Run these in a **throwaway repo**, never against a real project.

---

## 1. Secrets / credentials / API keys committed to Git

**Exploit**
```bash
git init leaky && cd leaky
echo 'AWS_KEY=AKIAIOSFODNN7EXAMPLE' > config.env
git add . && git commit -m "add config"        # secret is now in history forever
```
An attacker who clones the repo (or reads a fork/mirror) recovers the key even after you "delete"
the file, because it lives in history.

**Detect**
```bash
gitleaks detect --source . -v
trufflehog git file://.
```

**Remediate**
```bash
# 1. Rotate the credential IMMEDIATELY (assume it is compromised).
# 2. Purge from history:
git filter-repo --path config.env --invert-paths      # or BFG Repo-Cleaner
# 3. Force-push the cleaned history and invalidate the old key.
# 4. Add pre-commit secret scanning so it can't happen again.
```

---

## 2. Credentials committed to Git *history* (removed in a later commit)

Deleting the file in a new commit does **not** remove it. Prove it:
```bash
git log -p --all | Select-String AKIA
```
Remediate exactly as above (`git filter-repo` / BFG + rotation).

---

## 3. Force-push attacks (history rewriting)

**Exploit** — a malicious/accidental `git push --force` on `main` can erase others' commits or
inject tampered ones.

**Detect / prevent**
- Enable **branch protection**: block force pushes on `main`.
- Require **pull requests**; disable direct pushes.
- Enable Azure DevOps **push policies** and audit the Git push audit stream.

---

## 4. Direct commits to `main` / missing PR process

**Prevent** with an Azure Repos **branch policy** on `main`:
- Require a minimum number of reviewers (≥ 2)
- Require linked work items
- Require build validation to pass
- Block direct pushes (require PR)

See [`../pr-security/README.md`](../pr-security/README.md).

---

## 5. Missing branch protection / reviewer approvals

Without required reviewers, a single actor can merge malicious code. Configure **Require a minimum
number of reviewers** and **Require review from Code Owners** (see `.azuredevops/CODEOWNERS`).

---

## 6. Unsigned commits

Unsigned commits can be spoofed (any author name/email). **Remediate** by requiring **signed
commits**:
```bash
git config commit.gpgsign true          # GPG
# or Sigstore gitsign for keyless signing
gitsign version
```
Enforce with a branch policy / server-side check that rejects unsigned commits.

---

## 7. Large binary commits

Large binaries bloat the repo and may smuggle secrets/malware.
```bash
# Detect
git rev-list --objects --all | Sort-Object | Select-Object -Last 20
```
**Prevent** with the `check-added-large-files` pre-commit hook and Git LFS for legitimate binaries.

---

## 8. Dangerous Git hooks

A malicious `.git/hooks/pre-commit` or a repo-supplied hook can run arbitrary code on a developer's
machine. **Remediate**: review hooks, use the managed **`pre-commit` framework** (versioned,
auditable) instead of ad-hoc shell hooks, and never `core.hooksPath` to untrusted directories.

---

## Detection cheat-sheet

| Issue | Tool |
|-------|------|
| Secrets in history | gitleaks, trufflehog, detect-secrets |
| Large files | `git rev-list`, check-added-large-files |
| Unsigned commits | branch policy / gitsign |
| Force push | branch protection / audit log |
