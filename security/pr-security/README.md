# Pull Request Security Lab

Enforce a secure code-review process using Azure Repos branch policies.

## Required controls on `main`

| Control | Azure Repos setting |
|---------|---------------------|
| Mandatory pull requests | Branch policy → block direct pushes |
| Minimum reviewers | "Require a minimum number of reviewers" = **2** |
| Code owners | "Require review from Code Owners" (uses `.azuredevops/CODEOWNERS`) |
| Branch protection | Restrict who can push; block force push |
| Build validation | "Build validation" → run the secure pipeline on every PR |
| Security checks | Add Gitleaks/Checkov/Trivy as PR-blocking build steps |
| Signed commits | Server-side check / `gitsign`; reject unsigned |
| Status checks | Require all status checks to pass before merge |
| Reset votes on new push | Re-review after changes |
| Linked work items | Require a work item association |

## Configure via CLI (Azure DevOps)

```bash
# Require a minimum of 2 reviewers on main
az repos policy approver-count create \
  --repository-id <repo-id> --branch main \
  --minimum-approver-count 2 --creator-vote-counts false \
  --reset-on-source-push true --blocking true --enabled true

# Require build validation (the secure pipeline) on PRs to main
az repos policy build create \
  --repository-id <repo-id> --branch main \
  --build-definition-id <pipeline-id> --blocking true --enabled true \
  --queue-on-source-update-only true --valid-duration 720

# Require Code Owner review
az repos policy required-reviewer create \
  --repository-id <repo-id> --branch main \
  --required-reviewer-ids <group-id> --path-filter "/iac/*;/pipelines/*" \
  --blocking true --enabled true
```

## Demo scenario

1. Create a feature branch, add a secret, open a PR to `main`.
2. Build validation runs the secure pipeline → **Gitleaks fails the PR**.
3. PR cannot be completed until the secret is removed **and** 2 reviewers (incl. a code owner)
   approve.

## Expected outcome

Learners cannot merge insecure code to `main`; every change is peer-reviewed, scanned, and signed.

See `.azuredevops/CODEOWNERS` for the ownership map.
