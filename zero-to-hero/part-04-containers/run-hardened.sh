#!/usr/bin/env bash
# Part 4 demo - runtime hardening (control #5).
# Even a good image should be RUN with guardrails. These flags shrink what an attacker
# can do if they compromise the process.
set -eu

IMAGE="${1:-demo-secure}"

docker run --rm -p 3000:3000 \
  --read-only \
  --tmpfs /tmp \
  --cap-drop all \
  --security-opt no-new-privileges \
  --pids-limit 100 \
  --memory 256m \
  --cpus 0.5 \
  "$IMAGE"

# Flag reference:
#   --read-only                      filesystem is read-only
#   --tmpfs /tmp                     allow writes only to an in-memory /tmp
#   --cap-drop all                   drop all Linux capabilities
#   --security-opt no-new-privileges process can never escalate privileges
#   --pids-limit 100                 cap processes (anti fork-bomb / DoS)
#   --memory 256m / --cpus 0.5       cap resources so one container can't starve others
