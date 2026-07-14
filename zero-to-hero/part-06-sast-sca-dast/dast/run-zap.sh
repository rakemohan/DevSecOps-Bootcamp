#!/usr/bin/env bash
# DAST (Dynamic Application Security Testing) with OWASP ZAP baseline scan.
#
# Runs ZAP's baseline scan against the RUNNING app and writes an HTML report.
# The baseline scan spiders the app and runs passive checks (fast, safe for CI).
#
# Prereqs: Docker running, and the demo app reachable at TARGET.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 1) Build & run the target app (host port 5000).
echo "==> Building and starting the target app"
docker build -t dvsc-demo-app "$HERE/../app"
docker rm -f dvsc-demo-app 2>/dev/null || true
docker run -d --name dvsc-demo-app -p 5000:5000 dvsc-demo-app
sleep 3

# 2) Point ZAP at it. On Docker Desktop the host is host.docker.internal.
TARGET="${TARGET:-http://host.docker.internal:5000}"
echo "==> Running OWASP ZAP baseline scan against $TARGET"
docker run --rm -v "$HERE:/zap/wrk:rw" -t ghcr.io/zaproxy/zaproxy:stable \
  zap-baseline.py -t "$TARGET" -r zap-report.html || true

echo
echo "Report written to $HERE/zap-report.html"
echo "Expect alerts: missing security headers (CSP, X-Content-Type-Options,"
echo "X-Frame-Options), server leaks version, etc."
echo
echo "Cleanup:  docker rm -f dvsc-demo-app"
