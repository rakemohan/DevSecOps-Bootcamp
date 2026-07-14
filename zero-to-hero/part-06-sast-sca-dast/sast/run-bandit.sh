#!/usr/bin/env bash
# Lightweight, fully-local SAST alternative to SonarQube using Bandit.
# Great for CI or quick checks - no server required.
#   pip install bandit
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Running Bandit SAST against the demo app"
bandit -r "$HERE/../app" -f screen || true

echo
echo "Expected findings: hardcoded_password, sql via string building,"
echo "use of eval (B307), flask debug=True (B201), bind all interfaces (B104)."
