# Part 4 — Container Security

> Based on **Episode 4** of the *DevSecOps Zero to Hero* series.
> Five controls that take a Dockerfile from "works" to "production-secure".

Containers are where beginners "completely mess up" security. The Docker daemon runs as **root**,
so a container running as root + a container escape = **root on the host**. This part fixes that.

---

## The 5 controls

| # | Control | File |
| - | ------- | ---- |
| 1 | Run as **non-root** user | [`secure/Dockerfile`](secure/Dockerfile) (`USER nonroot`) |
| 2 | **Multi-stage** build (smaller, fewer packages) | [`secure/Dockerfile`](secure/Dockerfile) |
| 3 | **Distroless** base image (no shell/apt) | [`secure/Dockerfile`](secure/Dockerfile) |
| 4 | `.dockerignore` | [`app/.dockerignore`](app/.dockerignore) |
| 5 | **Runtime hardening** flags | [`run-hardened.sh`](run-hardened.sh) |

The sample app is a tiny Node HTTP server in [`app/`](app/).

---

## Insecure vs secure

### Insecure — [`insecure/Dockerfile`](insecure/Dockerfile)
```dockerfile
FROM node:20        # ~400 MB, full OS, apt + shells
COPY . .            # copies .git/.env/node_modules too (no .dockerignore)
CMD ["node","app.js"]   # runs as ROOT
```

### Secure — [`secure/Dockerfile`](secure/Dockerfile)
```dockerfile
FROM node:20-slim AS build           # build stage (has npm)
...
FROM gcr.io/distroless/nodejs20-debian12:nonroot   # runtime: no shell, no apt, non-root
COPY --from=build /usr/src/app /usr/src/app
USER nonroot
CMD ["app.js"]
```

### Why it's better
- **Non-root** (#1): drop `USER` and the container runs as root — add a non-root user (or use the
  distroless `:nonroot` tag) so a compromise doesn't hand over host root.
- **Multi-stage** (#2): build tools live only in the build stage; the final image ships just the
  app. In the episode: **~400 MB → ~80 MB** (≈80% smaller).
- **Distroless** (#3): removes `apt`, shells, and system binaries an attacker would use to pivot.
  In the episode: **~80 MB → ~52 MB**, and there's *no shell to exec into*.
- **`.dockerignore`** (#4): stops `COPY . .` from baking in `.git`, `.env`, `node_modules`.

> Distroless trade-off: you depend on the registry (e.g. `gcr.io/distroless`) keeping images
> current, so the newest language version may lag (episode used Node 20, not 25).

---

## Build & compare (needs Docker running)
```bash
cd app

# Insecure image (fat, root)
docker build -f ../insecure/Dockerfile -t demo-insecure .
docker run --rm demo-insecure id            # uid=0(root)  <-- bad

# Secure image (distroless, non-root, multi-stage)
docker build -f ../secure/Dockerfile -t demo-secure .
docker images | grep demo-                  # compare sizes

# Run the secure image with runtime hardening
bash ../run-hardened.sh demo-secure
curl localhost:3000
```
(Distroless has no shell, so `docker run demo-secure id` won't work — inspect with
`docker inspect` / image config instead. That missing shell **is** the security feature.)

---

## Runtime hardening (#5) — [`run-hardened.sh`](run-hardened.sh)
| Flag | Protects against |
| ---- | ---------------- |
| `--read-only` + `--tmpfs /tmp` | attacker writing to the container FS / host |
| `--cap-drop all` | using extra Linux capabilities |
| `--security-opt no-new-privileges` | privilege escalation (setuid, etc.) |
| `--pids-limit 100` | fork bombs / process-exhaustion DoS |
| `--memory` / `--cpus` | one container starving others on the host |

---

## Exercises
1. Add a `USER node` line to `insecure/Dockerfile` and confirm `id` is no longer `uid=0`.
2. Build both images and record the size difference.
3. Try to `docker exec -it demo-secure sh` — note it fails (no shell = smaller attack surface).

## Key takeaways
- Never run containers as root; prefer **distroless + non-root**.
- **Multi-stage** builds cut size *and* attack surface.
- Harden at **runtime** too, not just at build time.

➡️ Next: **Part 5 — Kubernetes security**.
