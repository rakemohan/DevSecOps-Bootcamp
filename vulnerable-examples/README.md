# Vulnerable Examples — Index

Standalone, deliberately insecure snippets referenced by the labs. Each maps to a hardened
version in [`../secure-examples/`](../secure-examples/).

> ⚠️ Teaching material only. Never run against real data or deploy.

| # | Vulnerability | Vulnerable file | Secure counterpart |
|---|---------------|-----------------|--------------------|
| 1 | Hardcoded password | `app/vulnerable/app.py` (`DB_PASSWORD`) | `app/secure/app.py` |
| 2 | Hardcoded API key | `app/vulnerable/app.py` (`AWS_API_KEY`) | `app/secure/app.py` |
| 3 | SQL injection | `app/vulnerable/app.py` (`/login`) | `app/secure/app.py` |
| 4 | Command injection | `app/vulnerable/app.py` (`/ping`) | `app/secure/app.py` |
| 5 | Weak cryptography | `app/vulnerable/app.py` (`/hash`) | `app/secure/app.py` |
| 6 | Logging sensitive info | `app/vulnerable/app.py` (`/login`) | `app/secure/app.py` |
| 7 | Insecure deserialization | `app/vulnerable/app.py` (`/load`) | `app/secure/app.py` |
| 8 | Missing input validation | `app/vulnerable/app.py` (`/ping`) | `app/secure/app.py` |
| 9 | Insecure dependency | `app/requirements.txt` (`requests==2.19.1`) | pinned/updated |
| 10| Debug + bind 0.0.0.0 | `app/vulnerable/app.py` (`__main__`) | `app/secure/app.py` |
| 11| Public storage / open NSG | `iac/arm/insecure/`, `iac/bicep/insecure/` | `iac/**/secure/` |
| 12| Insecure container | `containers/insecure/Dockerfile` | `containers/secure/Dockerfile` |
| 13| Insecure pipeline | `pipelines/azure-pipelines-insecure.yml` | `...-secure.yml` |
| 14| Secrets in Git history | `security/git-labs/` | remediation in same doc |
| 15| Malicious npm install script | `supply-chain/vulnerable/npm/package.json` (`postinstall`) | `supply-chain/secure/npm/` |
| 16| Known-vulnerable npm packages | `supply-chain/vulnerable/npm/package.json` | `supply-chain/secure/npm/package.json` |
| 17| Known-vulnerable pip packages | `supply-chain/vulnerable/pip/requirements.txt` | `supply-chain/secure/pip/requirements.txt` |

The full application source lives in [`../app/`](../app/) to keep a single source of truth; this
index tells you where every deliberately-vulnerable example lives.
