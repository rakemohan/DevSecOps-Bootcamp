# Azure Security Controls Lab

Demonstrations of the Azure-native controls that enforce security across the SDLC. Prefer
**free-tier** where available; Defender plans are noted where they incur cost (30-day free trial).

## 1. Azure Policy (Policy as Code)

Deny insecure resources at the control plane. Example: deny storage accounts that allow public
blob access — see [`policy-deny-public-storage.json`](policy-deny-public-storage.json).

```bash
az policy definition create --name deny-public-blob \
  --rules security/azure-controls/policy-deny-public-storage.json --mode All
az policy assignment create --name deny-public-blob --policy deny-public-blob \
  --scope /subscriptions/<sub-id>
```

## 2. Microsoft Defender for Cloud

- **Free**: Foundational CSPM, Secure Score, recommendations.
- **Paid (trial)**: Defender for Servers/Containers/DevOps (workload protection).

```bash
az security pricing create -n VirtualMachines --tier Standard    # enables Defender for Servers
```

## 3. Azure RBAC (least privilege)

Assign the *narrowest* built-in role. Example: reader for auditors, `Key Vault Secrets User`
instead of Owner.
```bash
az role assignment create --assignee <objectId> \
  --role "Key Vault Secrets User" --scope <kv-resource-id>
```

## 4. Managed Identity (no stored secrets)

Give the workload a **system-assigned managed identity** so it authenticates to Key Vault / SQL
without any credential in code or pipeline.
```bash
az webapp identity assign -g <rg> -n <app>
```

## 5. Azure Key Vault (secret management)

Store DB passwords / API keys; reference them from App Service and pipelines.
```bash
az keyvault create -n <kv> -g <rg> --enable-rbac-authorization true
az keyvault secret set --vault-name <kv> -n DbPassword --value <secret>
```

## 6. Conditional Access & Privileged Identity Management (PIM)

- **Conditional Access**: require MFA + compliant device for admin sign-in.
- **PIM**: make privileged roles **eligible** (just-in-time) instead of permanent.

## 7. Private Endpoints

Remove public exposure — reach PaaS (Storage, SQL, Key Vault) over a private IP inside the VNet,
`publicNetworkAccess: Disabled`.

## 8. Defender for Containers & Defender for DevOps

- **Defender for Containers**: registry + runtime scanning for AKS/ACR.
- **Defender for DevOps** (Defender CSPM): surfaces Azure DevOps/GitHub posture, secret and IaC
  findings into Defender for Cloud.

## Expected outcome

Learners connect each pipeline/app risk to an Azure-native preventative or detective control and
can enable at least Azure Policy deny + Key Vault + Managed Identity on the free tier.
