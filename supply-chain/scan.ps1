<#
.SYNOPSIS
  Runs dependency / supply-chain scans for the npm and pip labs.
.DESCRIPTION
  Safe to run: the npm step generates a lockfile with --ignore-scripts so the
  deliberately malicious postinstall hook never executes.
  Requires: node + npm (for npm audit) and pip-audit (pip install pip-audit).
#>
param(
  [switch]$InstallTools
)

$ErrorActionPreference = "Continue"
$here = $PSScriptRoot

if ($InstallTools) {
  Write-Host "Installing pip-audit..." -ForegroundColor Cyan
  pip install --quiet pip-audit
}

Write-Host "`n=== npm audit (vulnerable) — expect several advisories ===" -ForegroundColor Green
Push-Location "$here/vulnerable/npm"
npm install --package-lock-only --ignore-scripts | Out-Null
npm audit
Pop-Location

Write-Host "`n=== pip-audit (vulnerable) — expect several CVEs ===" -ForegroundColor Green
pip-audit -r "$here/vulnerable/pip/requirements.txt"

Write-Host "`n=== pip-audit (secure) — expect a clean pass ===" -ForegroundColor Green
pip-audit -r "$here/secure/pip/requirements.txt"

Write-Host "`nDone. Compare vulnerable vs secure findings above." -ForegroundColor Cyan
