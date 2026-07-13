# 04 — Access Requirements & Cost

For every lab: the Azure roles, Azure DevOps permissions, Git permissions, and subscription
permissions required, plus estimated cost and free-tier availability. **Prefer free-tier
resources everywhere.**

## Global principle: least privilege

Grant the **narrowest** role that lets the lab succeed. Use **PIM** for just-in-time elevation and
**Managed Identity** instead of stored credentials wherever possible.

## Per-lab access matrix

| Lab | Azure role | Azure DevOps permission | Git permission | Subscription | Est. cost | Free tier? |
|-----|-----------|-------------------------|----------------|--------------|:---------:|:----------:|
| App / pre-commit / SAST | none | Contributor (repo) | Read/Write | none | $0 | ✅ local |
| Secret detection | none | Contributor (repo) | Read/Write | none | $0 | ✅ local |
| Git security labs | none | Project Admin (for branch policy) | Force-push (throwaway repo) | none | $0 | ✅ |
| IaC scanning | none | Contributor | Read | none | $0 | ✅ local |
| IaC **deploy** (ARM/Bicep) | Contributor on RG | Contributor | Read | Deploy to RG | ~$0–5 | ✅ mostly |
| Key Vault | Key Vault Administrator (setup), Key Vault Secrets User (app) | — | — | Reader+ | ~$0.03/10k ops | ✅ |
| Azure Policy | Resource Policy Contributor | — | — | Subscription scope | $0 | ✅ |
| Managed Identity / RBAC | User Access Administrator (assign), Contributor | — | — | RG scope | $0 | ✅ |
| Container build/scan | none | Contributor | Read | none | $0 | ✅ local |
| ACR push | AcrPush | — | — | Reader+ | ~$0.17/day (Basic) | ⚠️ small cost |
| Pipeline (secure) | via service connection identity | Build Admin, create service connection | Read | Contributor (deploy stage) | $0 (1 free MS-hosted parallel job) | ✅ |
| PR security | — | Project Administrator (branch policy) | Contribute, Bypass off | — | $0 | ✅ |
| Defender for Cloud (CSPM) | Security Reader / Security Admin | — | — | Subscription | $0 CSPM | ✅ free CSPM |
| Defender workload plans | Security Admin | — | — | Subscription | paid | 30-day trial |
| AKS (optional) | Contributor | — | — | Deploy | ~$0.10/hr/node + LB | ⚠️ cost, delete after |
| App Service | Contributor | — | — | Deploy | Free (F1) tier | ✅ F1 free |

## Free-tier notes

- **Azure free account:** $200 credit (30 days) + always-free services.
- **Azure DevOps:** free for up to 5 users, 1 free Microsoft-hosted CI/CD parallel job.
- **App Service F1**, **B-series burstable**, and most control-plane operations (Policy, RBAC,
  identities) are free.
- **Costs to watch:** ACR Basic (~$5/mo), AKS nodes + Load Balancer, Defender workload plans,
  public IPs. **Always run [`../scripts/cleanup-azure.ps1`](../scripts/cleanup-azure.ps1) after
  each lab.**
