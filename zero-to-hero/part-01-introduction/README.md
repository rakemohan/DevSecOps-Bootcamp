# Part 1 — Introduction to DevSecOps & Threat Modeling

> Based on **Episode 1** of the *DevSecOps Zero to Hero* series.
> By the end you will understand what DevSecOps really is, the shift-left principle, and you will
> have produced a **threat model + PDF security report** for a two-tier web app using
> **OWASP Threat Dragon** (STRIDE framework).

---

## 1. Concept notes

### What is DevSecOps?
DevSecOps is **not** a separate role or team from DevOps. It is simply **DevOps with a security
mindset** — a DevOps engineer who thinks about security in *every* activity they perform.

The term became popular because early DevOps focused on CI/CD, Kubernetes, and IaC but **not**
on the security of those tasks, which created real risks for organizations.

### The scope of DevSecOps (it is *not* just CI/CD)
A common myth is that adding "two or three stages to a pipeline" makes you DevSecOps. The real
scope covers every DevOps activity:

| DevOps activity | Example security control a DevSecOps engineer adds |
| --------------- | -------------------------------------------------- |
| **Git** | Pre-commit hooks to block secrets/PEM files; strict RBAC on repos |
| **IaC (Terraform)** | Secret management with Vault; scan manifests; secure the state file |
| **Scripting (Python/Shell)** | Pick non-vulnerable package versions; check the vuln database |
| **Containers** | No root user; distroless images; multi-stage builds |
| **Kubernetes** | VPC + private subnets; secrets management; policies |
| **CI/CD** | Stages for SAST, SCA, container scanning (Trivy/Snyk) |

### Shift-left principle
Imagine a timeline: **left** = where development starts, **right** = production.

- ❌ *Shift right* (the old way): security was only considered **after** deploying to production.
- ✅ *Shift left*: security is considered **at the start** — when you create the repo, install
  Terraform, build the cluster, etc.

### Why DevSecOps matters *more* in the age of AI
AI now writes 60–80% of code in many companies. AI often uses **outdated packages**,
**non-compliant packages**, or copies **buggy/vulnerable** code. Human reviewers usually check
that code *works*, not that it is *secure*. Strong DevSecOps pipelines (SCA, SAST, container
scanning) catch what AI and reviewers miss — so DevSecOps demand grows **with** AI adoption.

### Threat modeling (the demo topic)
When you join a company with legacy pipelines, you need to *convince* people to adopt DevSecOps.
**Threat modeling** lets you **identify → analyze → mitigate** issues and produce a shareable
**PDF report** for management and dev teams.

- Tool used: **OWASP Threat Dragon** (free & open source).
- Framework used internally: **STRIDE** (created by Microsoft):
  **S**poofing, **T**ampering, **R**epudiation, **I**nformation disclosure,
  **D**enial of service, **E**levation of privilege.

---

## 2. Hands-on demo — threat model a two-tier web app

We model the exact architecture from the video:

```
[User] --HTTPS--> [Web Application] --DB query--> [MongoDB]
   |                                                  |
   +--------- Internet (trust boundary) --------------+  (no auth, unencrypted DB)
```

### Option A — Import the ready-made model (fastest)
1. Install **OWASP Threat Dragon**: <https://www.threatdragon.com/> → *Download installers*
   (desktop app for Windows/macOS/Linux), or use the web version.
2. Open Threat Dragon → **Open an existing threat model** → *Local threat model / Import file*.
3. Select [`threat-models/two-tier-web-app.json`](threat-models/two-tier-web-app.json).
4. Open the **Two-Tier Web App** diagram. You will see `MongoDB` and `Web Application` in **red**
   because they carry open threats.
5. Click **Report** (top right) → review the generated report → **Print / Save as PDF**.

### Option B — Build it from scratch (learn the tool)
1. Threat Dragon → **Create a new, empty threat model**.
2. Set **Title** = `Two-Tier Web App`, **Owner** = your name → **Add a new diagram** (STRIDE).
3. Drag components from the palette (only four are needed):
   - **Actor** → rename to `User`; leave *Provides authentication* unchecked.
   - **Process** → rename to `Web Application`; tick *Web application*, leave the questions default.
   - **Store** → rename to `MongoDB`; set *Stores credentials* = yes,
     *Encrypted* = no, *Is a log* = no.
   - **Data flow** → connect `User → Web Application` and `Web Application → MongoDB`.
   - **Trust boundary** → draw between `User` and `Web Application` (label it `Internet`).
4. Select the `MongoDB` store → **New threat by context**. Threat Dragon auto-suggests threats
   (information disclosure, elevation of privilege, denial of service, …). Apply them — the node
   turns **red**. Repeat for `Web Application`.
5. Any threat you have already handled elsewhere: open it → set **Status = Mitigated** (turns
   green), like a Jira workflow. You can collaborate with your team on this.
6. Click **Report** → **Save as PDF** and share it with management/dev/security.

### What "good" looks like
The report summarizes total threats, mitigated count, criticality, the architecture diagram, and
the per-component vulnerability list — exactly the artifact you bring to a meeting to justify
onboarding DevSecOps.

> 💡 Explore the built-in examples in Threat Dragon (e.g. *Online game*, *Three tier web app*) to
> see how larger architectures are modeled and reported.

---

## 3. The included model

[`threat-models/two-tier-web-app.json`](threat-models/two-tier-web-app.json) is a valid
Threat Dragon **v2.3** model containing:

- 1 actor (`User`), 1 process (`Web Application`), 1 store (`MongoDB`)
- 2 data flows + an `Internet` trust boundary
- **12 STRIDE threats** (8 on MongoDB, 4 on the Web Application) with severity, description,
  and mitigation for each.

---

## 4. Try it yourself / exercises
1. Add a second store (e.g. a **cache**) and model its threats.
2. Mark 3 threats as **Mitigated** and regenerate the report — watch the summary change.
3. Re-model your *own* application's architecture and export a PDF for your team.

## Key takeaways
- DevSecOps = DevOps + security mindset, applied **everywhere**, as early as possible (shift-left).
- Threat modeling with STRIDE + Threat Dragon turns "we should be more secure" into a concrete,
  shareable report.

➡️ Next: **Part 2 — DevSecOps with Git & GitHub** (coming next).
