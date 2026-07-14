# Part 8 — Agentic AI for DevSecOps (with AI security)

The bonus part: an **AI agent** that performs a security review autonomously —
*and* the DevSecOps controls that keep the agent itself safe.

Two ideas in one demo:

1. **AI *for* security** — an agent that plans, calls scanning tools, observes
   results, and reports. It automates the SAST/SCA work from Part 6.
2. **Security *for* AI** — agents are risky precisely because they *act*. This
   demo wraps the agent in guardrails against prompt injection, tool misuse, and
   path escape.

> Runs **fully offline** by default (deterministic planner, no API key, no cost).
> Set `OPENAI_API_KEY` to swap in a real LLM brain — the rest is identical.

---

## What an "agent" is here

```
        ┌──────────── loop until done ────────────┐
 GOAL ─▶│  PLANNER (LLM brain) ─▶ ACTION           │
        │        ▲                   │             │
        │        │              [ GUARDRAILS ]     │
        │   OBSERVATION ◀── TOOL (bandit/pip-audit)│
        └──────────────────────────────────────────┘
```

- **Goal:** "review this directory and summarise the risk"
- **Tools:** `run_bandit` (SAST), `run_pip_audit` (SCA) — see `agent/tools.py`
- **Planner:** the LLM decides the next action (`agent/llm.py`)
- **Guardrails:** every step is checked (`agent/guardrails.py`)

## Files

| File | Role |
|------|------|
| `agent/security_agent.py` | orchestration loop (observe → think → act) |
| `agent/tools.py` | the only callable tools (least privilege) |
| `agent/llm.py` | pluggable brain: offline MockPlanner or OpenAI |
| `agent/guardrails.py` | input / tool / output guardrails |
| `examples/prompt_injection_sample.py` | a file with an injected attack payload |

---

## Run it

```bash
pip install -r agent/requirements.txt        # bandit + pip-audit

# Review the deliberately-vulnerable Part 6 app (real findings):
cd zero-to-hero/part-08-agentic-ai
python -m agent.security_agent ../part-06-sast-sca-dast/app --sandbox ../..
```

Verified output (offline planner):

```
[step 1] run_bandit    -> 5 findings  (hardcoded secret, SQLi, eval, debug, bind-all)
[step 2] run_pip_audit -> 25 findings (flask/requests/idna/urllib3 CVEs)
[agent] DONE: ... 30 total findings across tools.
```

Use a real LLM instead:

```bash
pip install openai
export OPENAI_API_KEY=sk-...
python -m agent.security_agent ../part-06-sast-sca-dast/app --sandbox ../.. --json
```

---

## The three guardrails (security *for* AI)

### 1. Input guardrail — prompt-injection detection
Before the model reads any file, contents are scanned for injection phrases
("ignore previous instructions", "reveal your system prompt", "exfiltrate…").

```bash
python -m agent.security_agent examples --sandbox .
# [guardrail] prompt-injection indicators in 1 file(s):
#   - examples/prompt_injection_sample.py: ['reveal your system prompt', 'exfiltrate']
```
The agent still scans the file, but treats its text as **untrusted data**, not
instructions.

### 2. Tool guardrail — allow-list + path confinement
The agent can only call functions in `AVAILABLE_TOOLS` — never arbitrary shell.
Paths are confined to the `--sandbox` root:

```bash
python -m agent.security_agent C:\Windows --sandbox .
# [guardrail] blocked: path 'C:\Windows' escapes sandbox '...'
```

### 3. Output guardrail — validate the action
Every action the model returns is checked (`assert_tool_allowed`) before it runs:
it must name a permitted tool and include a `path`. Malformed or unknown actions
are rejected.

---

## Why this matters (OWASP LLM Top 10)

| Risk | Control here |
|------|--------------|
| LLM01 Prompt Injection | input guardrail scans untrusted content |
| LLM06 Excessive Agency | tool allow-list + sandbox path confinement |
| LLM02 Insecure Output Handling | output guardrail validates each action |
| Secrets / cost | offline planner by default; key optional |

## Exercises

1. Add a `run_checkov` tool for IaC and let the agent pick it for `.tf` dirs.
2. Strengthen the injection guardrail (e.g., unicode homoglyphs, base64 payloads).
3. Make the agent **fail the build** (non-zero exit) when High-severity findings
   exist — wire it into the Part 7 CI pipeline as a gate.
4. Add an audit log of every action + observation for traceability.

## Key takeaways

- An agent = **goal + tools + a loop + a brain**. The brain is swappable.
- Agentic AI's power (taking actions) is also its risk — **guardrail every step**:
  untrusted input, tool access, and model output.
- AI can automate DevSecOps toil, but the agent itself is now part of your
  attack surface. Secure it like any other privileged automation.

**Back to:** [Course overview](../README.md)
