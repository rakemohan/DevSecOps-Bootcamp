# App Security Lab — Vulnerable vs. Secure

This module contains a deliberately vulnerable Flask app (`vulnerable/app.py`) and a hardened
counterpart (`secure/app.py`). Each vulnerability below lists the flaw, why it matters, and the
remediation applied in the secure version.

| # | Vulnerability | Vulnerable line(s) | Secure remediation |
|---|---------------|--------------------|--------------------|
| 1 | **Hardcoded password** | `DB_PASSWORD = "SuperSecret123!"` | Load from `os.environ` / Key Vault |
| 2 | **Hardcoded API key & secret** | `AWS_API_KEY`, `STRIPE_SECRET` | Inject from Key Vault, keep out of source |
| 3 | **SQL injection** | `query = "... '%s' ..." % (...)` | Parameterised query `execute(sql, (a, b))` |
| 4 | **Command injection** | `subprocess.check_output(..., shell=True)` | `subprocess.run([...])`, no shell |
| 5 | **Weak cryptography** | `hashlib.md5(...)` | `hashlib.sha256(...)` / scrypt for passwords |
| 6 | **Logging sensitive info** | `logging.info("... password=%s", ...)` | Redact; never log secrets |
| 7 | **Insecure deserialization** | `pickle.loads`, `yaml.load(Loader)` | `json.loads`, `yaml.safe_load` |
| 8 | **Missing input validation** | raw `host` / `username` used directly | regex allow-list + type checks |
| 9 | **Insecure dependency usage** | `requests.get(url, verify=False)` | `verify=True` + timeout + https-only |
| 10 | **Debug mode / bind 0.0.0.0** | `app.run(host="0.0.0.0", debug=True)` | `127.0.0.1`, `debug=False`, WSGI server |

Plus an **insecure dependency** in `requirements.txt` (`requests==2.19.1`) for the
OWASP Dependency-Check / `pip-audit` lab.

## Detect it

```bash
# Static analysis
bandit -r app/vulnerable

# Semantic patterns
semgrep --config p/python app/vulnerable

# Vulnerable dependencies
pip install pip-audit && pip-audit -r app/requirements.txt
```

## Fix it

Diff the two files and apply changes one vulnerability at a time, re-running `bandit` after each
fix until the report is clean:

```bash
bandit -r app/secure   # should report no issues
```

## Expected outcome

Learners can (a) explain each weakness, (b) find it with an automated scanner, and (c) apply the
minimal correct remediation without breaking functionality (`app/tests/` still passes).
