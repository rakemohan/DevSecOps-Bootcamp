# Pre-Commit Security Lab

The [`pre-commit`](https://pre-commit.com) framework runs security checks **before** code is
committed — the cheapest place to catch problems (true "shift left").

The config lives at the repo root: [`../.pre-commit-config.yaml`](../.pre-commit-config.yaml).

## Hooks configured

| Hook | Purpose |
|------|---------|
| `gitleaks` | Block commits containing secrets |
| `detect-secrets` | Second-opinion secret scanning with a baseline |
| `black` | Auto-format Python |
| `flake8` | Lint Python style / errors |
| `bandit` | Python SAST (security bugs) |
| `checkov` | IaC security scanning |
| `check-added-large-files` | Block large binary commits |
| `detect-private-key` | Block committing private keys |

## Installation

```bash
pip install pre-commit detect-secrets bandit checkov
pre-commit install                 # installs the git hook
detect-secrets scan > .secrets.baseline
pre-commit run --all-files         # run against the whole repo once
```

## Demo scenario — a failing commit

```bash
echo 'password = "hunter2"' >> app/secure/app.py
git add app/secure/app.py
git commit -m "oops"
```
Result: **bandit** and/or **gitleaks** abort the commit:
```
Bandit...................................................................Failed
Detect hardcoded password (B105)
```

## Failure → remediation

1. Remove the hardcoded value.
2. Load it from `os.environ` / Key Vault.
3. `git commit` again — hooks pass, commit succeeds.

## Expected outcome

Every learner has working local hooks that block secrets, insecure code, and large files before
they ever reach the server.
