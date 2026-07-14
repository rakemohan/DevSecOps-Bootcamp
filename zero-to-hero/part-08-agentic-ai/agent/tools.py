"""
Security scanning tools the agent is allowed to call.

Each tool is a plain Python function that returns structured JSON. The agent
decides *which* tool to run, but it can only ever invoke functions registered
in TOOL_REGISTRY (see guardrails.py) - it cannot run arbitrary shell.
"""
from __future__ import annotations

import json
import shutil
import subprocess
from pathlib import Path


def _run(cmd: list[str]) -> tuple[int, str, str]:
    proc = subprocess.run(cmd, capture_output=True, text=True)
    return proc.returncode, (proc.stdout or ""), (proc.stderr or "")


def run_bandit(path: str) -> dict:
    """SAST: scan a Python source tree for insecure code patterns."""
    target = Path(path)
    if not target.exists():
        return {"tool": "bandit", "error": f"path not found: {path}"}
    code, out, err = _run(["python", "-m", "bandit", "-r", str(target), "-f", "json"])
    try:
        data = json.loads(out)
    except json.JSONDecodeError:
        return {"tool": "bandit", "error": "could not parse bandit output", "raw": (err or out)[:500]}
    findings = [
        {
            "id": r["test_id"],
            "severity": r["issue_severity"],
            "confidence": r["issue_confidence"],
            "issue": r["issue_text"],
            "file": r["filename"],
            "line": r["line_number"],
        }
        for r in data.get("results", [])
    ]
    return {"tool": "bandit", "count": len(findings), "findings": findings}


def run_pip_audit(path: str) -> dict:
    """SCA: scan a requirements.txt for dependencies with known CVEs."""
    req = Path(path)
    if req.is_dir():
        req = req / "requirements.txt"
    if not req.exists():
        return {"tool": "pip-audit", "error": f"requirements not found: {req}"}
    code, out, err = _run(["python", "-m", "pip_audit", "-r", str(req), "-f", "json"])
    try:
        data = json.loads(out)
    except json.JSONDecodeError:
        return {"tool": "pip-audit", "error": "could not parse output", "raw": (err or out)[:500]}
    deps = data.get("dependencies", data) if isinstance(data, dict) else data
    findings = []
    for dep in deps:
        for vuln in dep.get("vulns", []):
            findings.append(
                {
                    "package": dep.get("name"),
                    "version": dep.get("version"),
                    "id": vuln.get("id"),
                    "fix_versions": vuln.get("fix_versions", []),
                }
            )
    return {"tool": "pip-audit", "count": len(findings), "findings": findings}


# The ONLY tools the agent may call. Adding a tool here is an explicit,
# reviewable decision (least privilege for the agent).
AVAILABLE_TOOLS = {
    "run_bandit": run_bandit,
    "run_pip_audit": run_pip_audit,
}
