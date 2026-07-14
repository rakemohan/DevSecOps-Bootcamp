# Part 6 — SAST, SCA & DAST

Application security testing in the pipeline. This part takes a deliberately
**vulnerable Flask app** and runs the three classic scanning families against it:

| Type | Question it answers | Tool here | Video's tool |
|------|--------------------|-----------|--------------|
| **SAST** | Is *my code* insecure? (static) | Bandit (local) / SonarQube | SonarQube |
| **SCA**  | Are *my dependencies* insecure? | pip-audit | pip-audit |
| **DAST** | Is the *running app* insecure? | OWASP ZAP baseline | OWASP ZAP |

> SAST = "read the source". SCA = "check the ingredients". DAST = "attack it while it runs".
> A mature pipeline runs all three — they find different classes of bugs.

---

## The vulnerable app (`app/`)

`app/app.py` is a tiny Flask app with intentional flaws, one per scanner category:

| Vulnerability | Where | Caught by |
|---------------|-------|-----------|
| Hard-coded secret | `SECRET_KEY = "..."` | SAST |
| SQL injection | `/user?id=` string concat | SAST |
| `eval()` on user input (RCE) | `/calc?expr=` | SAST |
| `debug=True` + bind `0.0.0.0` | `app.run(...)` | SAST |
| Old vulnerable deps | `requirements.txt` (Flask 2.0.1, requests 2.19.1) | SCA |
| Missing security headers | live HTTP responses | DAST |

**Never deploy this. Lab use only.**

---

## 1. SAST

### Option A — Bandit (local, no server, verified working)

```bash
pip install bandit
bash sast/run-bandit.sh
```

Confirmed findings on this app:

| Bandit ID | Severity | Issue |
|-----------|----------|-------|
| B105 | Low | hardcoded_password_string (`SECRET_KEY`) |
| B608 | Medium | hardcoded_sql_expressions (SQL injection) |
| B307 | Medium | use of `eval` |
| B201 | High | flask_debug_true |
| B104 | Medium | bind all interfaces |

### Option B — SonarQube (as in the video)

```bash
bash sast/run-sonarqube.sh      # starts SonarQube in Docker on :9000
# then follow the printed steps: create project, get token, run sonar-scanner
```

`sast/sonar-project.properties` is pre-filled with `sonar.sources=../app`.
Tear down with `docker rm -f sonarqube`.

---

## 2. SCA — pip-audit (verified working)

```bash
pip install pip-audit
bash sca/run-sca.sh
```

Real output on this app: **25 known vulnerabilities across 4 packages**
(`flask`, `requests`, and the transitive `idna`, `urllib3`), e.g.:

```
flask    2.0.1   PYSEC-2023-62    fix: 2.2.5, 2.3.2
requests 2.19.1  PYSEC-2023-74    fix: 2.31.0
urllib3  1.23    PYSEC-2023-212   fix: 1.26.18, 2.0.7
```

The fix is simply to bump to the listed versions. `run-sca.sh` also writes
`sca/sca-report.json` for pipeline gating.

---

## 3. DAST — OWASP ZAP baseline

```bash
bash dast/run-zap.sh            # builds+runs the app, then ZAP baseline scan
```

This builds the app image, runs it on `:5000`, then runs ZAP's baseline scan
(spider + passive checks) and writes `dast/zap-report.html`. Typical alerts:
missing CSP / `X-Content-Type-Options` / `X-Frame-Options` headers and server
version disclosure.

> Requires Docker. On Docker Desktop the target is `host.docker.internal:5000`
> (already the default in the script). Cleanup: `docker rm -f dvsc-demo-app`.

---

## Putting it in a pipeline

The point of DevSecOps is **shift left** — run these on every push and fail the
build on high-severity findings:

```yaml
# sketch of a GitHub Actions job
- run: pip install bandit pip-audit
- run: bandit -r app -lll        # fail on High severity
- run: pip-audit -r app/requirements.txt   # non-zero exit on any CVE
# SonarQube / ZAP as separate stages against a deployed preview env
```

---

## Exercises

1. Fix each SAST finding (parametrised SQL, `ast.literal_eval`, env-var secret,
   `debug=False`) and re-run Bandit until it's clean.
2. Bump the deps to the versions pip-audit recommends and confirm 0 CVEs.
3. Add the security headers (e.g. via `flask-talisman`) and re-run ZAP.
4. Wire all three into a GitHub Actions workflow that fails the build.

## Key takeaways

- SAST, SCA and DAST are **complementary**, not interchangeable.
- SCA is often the highest ROI — most "your code" is actually dependencies.
- Automate in CI and gate on severity; a report nobody reads changes nothing.

**Next:** [Part 7 — Capstone](../part-07-capstone/README.md)
