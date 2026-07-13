<#
.SYNOPSIS
  Tears down all Azure resources created during the bootcamp to avoid charges.
.EXAMPLE
  ./cleanup-azure.ps1 -ResourceGroup devsecops-lab-rg
#>
param(
  [Parameter(Mandatory = $true)][string]$ResourceGroup
)

Write-Host "This will DELETE resource group '$ResourceGroup' and everything in it." -ForegroundColor Yellow
$confirm = Read-Host "Type the resource group name to confirm"
if ($confirm -ne $ResourceGroup) {
  Write-Host "Confirmation did not match. Aborting." -ForegroundColor Red
  exit 1
}

az group delete --name $ResourceGroup --yes --no-wait
Write-Host "Deletion started for '$ResourceGroup' (running in background)." -ForegroundColor Green
Write-Host "Verify with: az group show -n $ResourceGroup"
