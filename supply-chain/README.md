# Supply-Chain Security Lab 📦

Your dependencies are your biggest attack surface. A typical app ships far more **third-party**
code than first-party code — across **npm**, **pip**, and every other registry. This module shows
the main ways that dependency code turns into a compromise, and how to detect and fix each one.

> ⚠️ **Teaching material only.** Everything under `vulnerable/` is deliberately insecure. Never run
> `npm install` on the vulnerable manifest outside a throwaway lab — its `postinstall` hook
> demonstrates arbitrary code execution on install.

---

## The four supply-chain risks demonstrated

| # | Risk | Where it lives | How it bites |
|---|------|----------------|--------------|
| 1 | **Known-vulnerable versions** | `vulnerable/npm/package.json`, `vulnerable/pip/requirements.txt` | Packages pinned to versions with public CVEs (e.g. `lodash@4.17.4` prototype pollution, `requests==2.19.1` credential leak). |
| 2 | **Malicious install scripts** | `vulnerable/npm/package.json` (`postinstall`) | A lifecycle hook runs arbitrary code the moment you `npm install` — exactly how **event-stream** (2018) exfiltrated wallet keys. |
| 3 | **Typosquatting & dependency confusion** | `vulnerable/npm/package.json` (`express` floating range) | An attacker publishes `expresss` / `lodahs`, or a public package that shadows your internal name, and CI installs it. |
| 4 | **Unpinned versions / no lockfile** | floating `^` / `~` ranges, missing `package-lock.json` | A future patch release silently pulls new — possibly compromised — code into every build. |

Each has a hardened counterpart under [`secure/`](secure/).

---

## Detect it

### npm

```bash
cd supply-chain/vulnerable/npm

# Generate a lockfile WITHOUT executing any install scripts
npm install --package-lock-only --ignore-scripts

# Audit the resolved tree against the advisory database
npm audit                 # lists the known-vulnerable versions
npm audit --audit-level=moderate   # exit non-zero in CI on moderate+
```

### pip

```bash
# Audit the deliberately outdated deps — should FAIL with several CVEs
pip-audit -r supply-chain/vulnerable/pip/requirements.txt

# The hardened set — should PASS clean
pip-audit -r supply-chain/secure/pip/requirements.txt
```

Deeper tooling (also free): **OWASP Dependency-Check**, **Trivy** (`trivy fs`), **Grype**, and
**Syft** for an SBOM. See [`../docs/05-tool-selection.md`](../docs/05-tool-selection.md).

---

## Fix it

**npm**
- Pin **exact** versions (no `^` / `~`); commit `package-lock.json`.
- Set `ignore-scripts=true` in `.npmrc` to neutralise malicious lifecycle hooks.
- Run `npm audit --audit-level=moderate` (or `npm audit fix`) as a required CI gate.
- Pin the registry to avoid dependency confusion.

See [`secure/npm/package.json`](secure/npm/package.json) and [`secure/npm/.npmrc`](secure/npm/.npmrc).

**pip**
- Pin exact, patched versions; ideally add hashes and install with `--require-hashes`.
- Run `pip-audit` on every build.

See [`secure/pip/requirements.txt`](secure/pip/requirements.txt).

---

## In the pipeline

The secure pipeline already fails the build on dependency CVEs
(`pip-audit` + `trivy`). Add `npm audit --audit-level=moderate` as an equivalent gate for any
JavaScript/TypeScript project — see
[`../pipelines/azure-pipelines-secure.yml`](../pipelines/azure-pipelines-secure.yml).
