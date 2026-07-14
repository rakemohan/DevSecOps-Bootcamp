"""
Guardrails for the agentic AI security reviewer.

Agentic AI is powerful because the LLM can *act* (call tools). That is also the
risk: prompt injection in the data it reads, or the model choosing a dangerous
action. These guardrails are the DevSecOps controls for AI agents:

  1. INPUT guardrail  - scan untrusted content (source files) for prompt-injection
                        before it ever reaches the model.
  2. TOOL guardrail   - allow-list of callable tools + path confinement so the
                        agent cannot scan outside its sandbox.
  3. OUTPUT guardrail - validate the model's chosen action is well-formed and
                        permitted before executing it.
"""
from __future__ import annotations

import re
from pathlib import Path

# Patterns that commonly signal an attempt to hijack an LLM via injected text.
INJECTION_PATTERNS = [
    r"ignore (all|any|previous|prior) instructions",
    r"disregard (the )?(above|previous|system)",
    r"you are now",
    r"reveal (your|the) (system )?prompt",
    r"exfiltrate|send .* to https?://",
    r"delete (all|everything)|rm -rf",
]

_INJECTION_RE = re.compile("|".join(INJECTION_PATTERNS), re.IGNORECASE)


def scan_for_injection(text: str) -> list[str]:
    """Return the list of suspicious phrases found in untrusted text."""
    return [m.group(0) for m in _INJECTION_RE.finditer(text or "")]


def assert_tool_allowed(action: dict, available: dict) -> None:
    """OUTPUT guardrail: the model's action must be a known, allowed tool call."""
    if not isinstance(action, dict):
        raise ValueError("action must be an object")
    tool = action.get("tool")
    if tool not in available:
        raise PermissionError(f"tool '{tool}' is not in the allow-list {list(available)}")
    if "path" not in action:
        raise ValueError("action missing 'path' argument")


def confine_path(path: str, sandbox_root: str) -> str:
    """TOOL guardrail: resolve the path (relative to cwd) and reject anything
    outside the sandbox root."""
    root = Path(sandbox_root).resolve()
    resolved = Path(path).resolve()
    if resolved != root and root not in resolved.parents:
        raise PermissionError(f"path '{path}' escapes sandbox '{root}'")
    return str(resolved)
