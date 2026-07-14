# Part 3 — DevSecOps for Terraform (IaC Security)

> Based on **Episode 3** of the *DevSecOps Zero to Hero* series.
> Three sections: **best practices**, **Checkov** (misconfiguration scanning), and
> **HashiCorp Vault** (secrets management).

Terraform can be *syntactically perfect* and `terraform plan` can *succeed* while still creating
**insecure infrastructure** (e.g. a public S3 bucket). Linting and secret scanners won't catch
that — this is **misconfiguration**, and it needs dedicated tooling.

---

## Section 1 — Best practices

### Secure the state file
The Terraform **state file stores every managed attribute in plaintext**, including passwords and
private keys. Rules:
1. **Never commit `*.tfstate`** to Git (it's in the repo `.gitignore` / see Part 2's `gitignore.sample`).
2. Use an **encrypted, locked, remote backend**. See [`backend/backend.tf`](backend/backend.tf):
   S3 with `encrypt = true` + a DynamoDB lock table.
3. Mark sensitive outputs `sensitive = true` so they don't print to CLI logs.

### Other habits
- Pin provider versions; review modules before use.
- Run a Terraform `fmt`/`validate`/secret-scan pre-commit hook (Part 2).
- Scan for misconfigurations **before** apply (Section 2).

---

## Section 2 — Checkov (catch misconfigurations)

[`insecure/main.tf`](insecure/main.tf) creates an S3 bucket with public access **not** blocked
(`block_public_acls = false`, …) and no encryption. [`secure/main.tf`](secure/main.tf) fixes it:
public access blocked, KMS encryption, versioning, and access logging.

Run the comparison:
```bash
bash scan.sh
# or directly:
checkov -d insecure     # expect failures
checkov -d secure       # expect far fewer failures
```

### Verified results on this repo
| Config | Passed | Failed | Notable fixed checks |
| ------ | ------ | ------ | -------------------- |
| `insecure/` | 5 | 11 | — |
| `secure/`   | 18 | 9 | CKV_AWS_18 (logging), CKV_AWS_21 (versioning), CKV_AWS_145 (KMS encryption), public-access-block checks |

> Checkov auto-selects checks based on the resource type — scan an EC2 config and it runs
> EC2 checks instead. Hardening the bucket clears the **critical** findings (public access,
> encryption, versioning, logging). The `secure/` config still shows a few failures for *stricter*
> best practices (cross-region replication, MFA delete, lifecycle, event notifications) — that's
> Checkov being thorough; decide per-org which to enforce, and suppress the rest inline with
> `# checkov:skip=CKV_AWS_144:reason`.

---

## Section 3 — HashiCorp Vault (secrets management)

Instead of hard-coding cloud credentials in Terraform (or in GitHub secrets), Vault's **AWS
secrets engine** issues **short-lived, dynamic IAM users** (e.g. 10-minute TTL). Even if a
credential leaks, it expires almost immediately.

Files:
- [`vault/vault-dev.sh`](vault/vault-dev.sh) — start a **dev** Vault and configure the AWS secrets
  engine + a `dev-role` with a short lease. (Dev mode = learning only, no TLS.)
- [`vault/main.tf`](vault/main.tf) — Terraform that reads dynamic AWS creds from Vault via the
  `vault` provider, then creates a uniquely-named S3 bucket.
- [`vault/infra-create.yml`](vault/infra-create.yml) — GitHub Actions that gets those creds using
  **OIDC + JWT** (no long-lived keys in GitHub) and runs `terraform init/plan/apply`.

### The flow (interview-ready)
```
GitHub Actions --(OIDC JWT)--> Vault (jwt auth, bound to your repo + read policy)
Vault --(creates temp IAM user, 10-min TTL)--> returns AWS access/secret key
Terraform --(uses temp creds)--> creates infra on AWS
```
Vault never hands GitHub the *root* AWS credentials — only a disposable, short-lived user.

### Try it locally (no AWS needed to see the mechanics)
```bash
vault server -dev                       # terminal 1, note the Root Token
export VAULT_ADDR=http://127.0.0.1:8200
export VAULT_TOKEN=<root token>
export AWS_ACCESS_KEY_ID=...            # a real AWS admin key for Vault to use
export AWS_SECRET_ACCESS_KEY=...
bash vault/vault-dev.sh
vault read aws/creds/dev-role           # watch Vault mint a temporary IAM user
```

---

## Exercises
1. Add `aws_s3_bucket_versioning` to `insecure/main.tf` and re-run Checkov — watch CKV_AWS_21 flip to PASS.
2. Add a `# checkov:skip=CKV_AWS_144:not needed for logs` comment and confirm it's skipped.
3. Change the Vault lease to `5m` and confirm `vault read aws/creds/dev-role` shows the new TTL.

## Key takeaways
- Valid Terraform != secure Terraform. **Scan for misconfigurations** with Checkov, pre-apply.
- The **state file is sensitive** — encrypt it, lock it, never commit it.
- Use **Vault dynamic secrets** so credentials are short-lived and never hard-coded.

➡️ Next: **Part 4 — Container security**.
