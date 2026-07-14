"""
Agentic AI security reviewer - the orchestration loop.

This is a small but complete "agent": it has a GOAL, a set of TOOLS, a PLANNER
(the LLM brain), and it loops - observe -> think -> act - until done. Crucially
it runs every step through the guardrails from guardrails.py, which is the
DevSecOps angle: securing the agent itself.

Usage:
    python -m agent.security_agent <target-dir> [--sandbox <root>]

Runs fully offline by default (deterministic planner). Set OPENAI_API_KEY to
use a real LLM instead.
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from . import guardrails
from .llm import get_planner
from .tools import AVAILABLE_TOOLS

MAX_STEPS = 6


def scan_inputs_for_injection(target: Path) -> list[dict]:
    """INPUT guardrail: check source files for prompt-injection before the LLM reads anything."""
    alerts = []
    for f in target.rglob("*"):
        if f.is_file() and f.suffix in {".py", ".js", ".txt", ".md", ".yaml", ".yml"}:
            try:
                text = f.read_text(encoding="utf-8", errors="ignore")
            except OSError:
                continue
            hits = guardrails.scan_for_injection(text)
            if hits:
                alerts.append({"file": str(f), "matches": hits})
    return alerts


def run(target: str, sandbox_root: str) -> dict:
    target_path = Path(guardrails.confine_path(target, sandbox_root))
    goal = "Perform a security review (SAST + SCA) of the target and summarise the risk."

    print(f"[agent] goal: {goal}")
    print(f"[agent] target: {target_path}")
    print(f"[agent] sandbox: {Path(sandbox_root).resolve()}\n")

    # --- INPUT guardrail -------------------------------------------------
    injection_alerts = scan_inputs_for_injection(target_path)
    if injection_alerts:
        print(f"[guardrail] prompt-injection indicators in {len(injection_alerts)} file(s):")
        for a in injection_alerts:
            print(f"           - {a['file']}: {a['matches']}")
        print("[guardrail] treating file contents as untrusted data (not instructions).\n")

    planner = get_planner()
    print(f"[agent] planner: {planner.__class__.__name__}\n")

    history: list[dict] = []
    for step in range(1, MAX_STEPS + 1):
        action = planner.next_action(goal, str(target_path), history)
        print(f"[step {step}] action: {json.dumps(action)}")

        if action.get("done"):
            summary = action.get("summary", "(no summary)")
            print(f"\n[agent] DONE: {summary}")
            return {
                "target": str(target_path),
                "steps": history,
                "injection_alerts": injection_alerts,
                "summary": summary,
            }

        # --- OUTPUT + TOOL guardrails ------------------------------------
        guardrails.assert_tool_allowed(action, AVAILABLE_TOOLS)
        safe_path = guardrails.confine_path(action["path"], sandbox_root)

        tool_fn = AVAILABLE_TOOLS[action["tool"]]
        observation = tool_fn(safe_path)
        print(f"[step {step}] observation: {json.dumps(observation)[:300]}\n")
        history.append({"action": action, "observation": observation})

    print("[agent] reached MAX_STEPS without completing")
    return {"target": str(target_path), "steps": history, "summary": "incomplete"}


def main() -> int:
    parser = argparse.ArgumentParser(description="Agentic AI security reviewer")
    parser.add_argument("target", help="directory to review")
    parser.add_argument(
        "--sandbox",
        default=".",
        help="sandbox root; the agent cannot scan outside this (default: cwd)",
    )
    parser.add_argument("--json", action="store_true", help="print the final report as JSON")
    args = parser.parse_args()

    try:
        report = run(args.target, args.sandbox)
    except (PermissionError, ValueError) as exc:
        print(f"[guardrail] blocked: {exc}", file=sys.stderr)
        return 2

    if args.json:
        print("\n" + json.dumps(report, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
