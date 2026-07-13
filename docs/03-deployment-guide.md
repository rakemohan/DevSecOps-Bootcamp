# 03 — Hands-on Deployment Guide

An extremely detailed, click-by-click guide. **Assumes you have never used Azure DevOps before.**
Everything here targets **free tier** where possible. Run the cleanup script when done.

---

## Part 0 — Install local tools

| Tool | Install (Windows / winget) |
|------|----------------------------|
| Git | `winget install Git.Git` |
| Python 3.12 | `winget install Python.Python.3.12` |
| Docker Desktop | `winget install Docker.DockerDesktop` |
| Azure CLI | `winget install Microsoft.AzureCLI` |
| VS Code | `winget install Microsoft.VisualStudioCode` |
| Gitleaks | `winget install gitleaks` |
| Trivy | `winget install AquaSecurity.Trivy` |

```powershell
pip install pre-commit bandit checkov pip-audit detect-secrets
```

---

## Part 1 — Azure subscription setup

1. Go to <https://azure.microsoft.com/free> and create a **free account** ($200 credit / 30 days).
2. Sign in to the [Azure Portal](https://portal.azure.com).
3. Verify your subscription:
   ```powershell
   az login
   az account show --output table
   ```
4. Create a resource group for the labs:
   ```powershell
   az group create --name devsecops-lab-rg --location eastus
   ```

---

## Part 2 — Azure DevOps organization setup

1. Go to <https://dev.azure.com> and sign in with the **same** account.
2. Click **New organization** → name it (e.g. `contoso-devsecops`) → choose a region → **Continue**.
   *(Free for up to 5 users with 1 free parallel job.)*
3. Click **New project**:
   - Name: `DevSecOps-Bootcamp`
   - Visibility: **Private**
   - Version control: **Git**
   - Work item process: **Agile**
   - **Create project**.

---

## Part 3 — Repository creation & push

1. In your project → **Repos** → **Files**. Note the clone URL.
2. Locally, from this bootcamp folder:
   ```powershell
   cd C:\Personal\DevSecOpsDemo
   git init
   git add .
   git commit -m "Initial DevSecOps bootcamp import"
   git remote add origin https://dev.azure.com/<org>/DevSecOps-Bootcamp/_git/DevSecOps-Bootcamp
   git push -u origin main
   ```
   > If pre-commit hooks block the push because of the intentional teaching secrets, that's the
   > lab working. For the initial import you can commit with `--no-verify`, then study the findings.

---

## Part 4 — Service connection (secure, no stored secret)

Use **Workload Identity Federation** (recommended, no secret to leak):

1. Project → **Project settings** (bottom-left) → **Service connections** → **New service connection**.
2. Choose **Azure Resource Manager** → **Workload identity federation (automatic)**.
3. Select your **subscription** and **resource group** (`devsecops-lab-rg`).
4. Name it `devsecops-wif-connection` → **Save**.
5. Grant pipeline access when prompted.

---

## Part 5 — Key Vault + variable group

1. Create the vault and a secret:
   ```powershell
   az keyvault create -n devsecops-kv-<unique> -g devsecops-lab-rg --enable-rbac-authorization true
   az role assignment create --assignee <your-object-id> --role "Key Vault Secrets Officer" \
     --scope $(az keyvault show -n devsecops-kv-<unique> --query id -o tsv)
   az keyvault secret set --vault-name devsecops-kv-<unique> -n DB-PASSWORD --value "lab-only-secret"
   ```
2. In Azure DevOps → **Pipelines** → **Library** → **+ Variable group**.
3. Name it `devsecops-kv`, toggle **Link secrets from an Azure key vault as variables**.
4. Select your service connection + vault, **Add** the `DB-PASSWORD` secret → **Save**.

---

## Part 6 — Pipeline setup

1. **Pipelines** → **New pipeline** → **Azure Repos Git** → select your repo.
2. Choose **Existing Azure Pipelines YAML file** → path `/pipelines/azure-pipelines-secure.yml`.
3. **Save** (don't run yet).
4. Grant the pipeline permission to the variable group and service connection when prompted.

---

## Part 7 — Environment approvals (deploy gate)

1. **Pipelines** → **Environments** → **New environment** → name `production` → **Create**.
2. Open the environment → **⋮** → **Approvals and checks** → **+ Approvals**.
3. Add yourself as an approver → **Create**. Now the Deploy stage pauses for manual approval.

---

## Part 8 — Branch policies (PR security)

1. **Repos** → **Branches** → hover `main` → **⋮** → **Branch policies**.
2. Enable:
   - **Require a minimum number of reviewers** = 2, reset votes on push.
   - **Check for linked work items**.
   - **Build validation** → add your pipeline (runs on every PR).
   - **Require review from Code Owners** (uses `.azuredevops/CODEOWNERS`).
   - Under branch security, **block force push**.

---

## Part 9 — Resource deployment (IaC lab)

Deploy the **secure** Bicep template:
```powershell
az deployment group create -g devsecops-lab-rg \
  -f iac/bicep/secure/main.bicep \
  -p logAnalyticsId=$(az monitor log-analytics workspace create -g devsecops-lab-rg -n lab-law --query id -o tsv)
```

Try the **insecure** one to see Azure Policy deny it (after assigning the policy from
`security/azure-controls/`).

---

## Part 10 — Validation

- [ ] Pipeline runs; security gates execute.
- [ ] Introduce a secret → Gitleaks fails the build (see `pipelines/README.md`).
- [ ] PR to `main` is blocked without 2 reviewers + code owner.
- [ ] `checkov -d iac` fails on insecure, passes on secure.
- [ ] Deployment appears in the resource group.

---

## Part 11 — Cleanup (avoid charges!)

```powershell
./scripts/cleanup-azure.ps1 -ResourceGroup devsecops-lab-rg
```
Also delete the Azure DevOps project if no longer needed (**Project settings → Overview → Delete**).
