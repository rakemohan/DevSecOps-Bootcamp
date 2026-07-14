#!/usr/bin/env bash
# SCA (Software Composition Analysis) with pip-audit.
# Scans the pinned dependencies for known CVEs.
#   pip install pip-audit
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REQ="$HERE/../app/requirements.txt"

echo "==> pip-audit against $REQ"
pip-audit -r "$REQ" || true

echo
echo "==> Machine-readable report -> sca-report.json"
pip-audit -r "$REQ" -f json -o "$HERE/sca-report.json" || true
echo "Done. Expect ~25 CVEs across flask, requests, idna, urllib3."
