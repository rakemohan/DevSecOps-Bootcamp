<#
.SYNOPSIS
  Runs the full local DevSecOps scan suite against this repository.
.DESCRIPTION
  Mirrors the CI security gates so learners get identical results locally.
  Requires: python, pip, docker (for Trivy), and the tools below.
#>
param(
  [switch]$InstallTools
)

$ErrorActionPreference = "Continue"
$root = Split-Path $PSScriptRoot -Parent

if ($InstallTools) {
  Write-Host "Installing scan tools..." -ForegroundColor Cyan
  pip install --quiet bandit checkov pip-audit detect-secrets pre-commit
}

Write-Host "`n=== 1. Secret scan (gitleaks) ===" -ForegroundColor Green
gitleaks detect --source $root --config "$root/security/secret-detection/.gitleaks.toml" -v

Write-Host "`n=== 2. SAST (bandit) on secure app ===" -ForegroundColor Green
bandit -r "$root/app/secure"

Write-Host "`n=== 3. Dependency scan (pip-audit) ===" -ForegroundColor Green
pip-audit -r "$root/app/requirements.txt"

Write-Host "`n=== 4. Supply-chain scan (npm audit + pip-audit) ===" -ForegroundColor Green
Push-Location "$root/supply-chain/vulnerable/npm"
npm install --package-lock-only --ignore-scripts | Out-Null
npm audit
Pop-Location
pip-audit -r "$root/supply-chain/vulnerable/pip/requirements.txt"

Write-Host "`n=== 5. IaC scan (checkov) ===" -ForegroundColor Green
checkov -d "$root/iac" --compact

Write-Host "`n=== 6. Container scan (trivy) ===" -ForegroundColor Green
docker build -t devsecops-secure -f "$root/containers/secure/Dockerfile" $root
trivy image --severity HIGH,CRITICAL devsecops-secure

Write-Host "`nDone. Review findings above." -ForegroundColor Cyan
