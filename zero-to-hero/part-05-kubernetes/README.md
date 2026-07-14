# Part 5 — Kubernetes Security

> Based on **Episode 5** of the *DevSecOps Zero to Hero* series.
> "Kubernetes is an ocean" — six practical, layered controls with runnable manifests.

All YAML here is validated for syntax. To run the demos you need a cluster (kind/minikube/EKS);
network policies need a CNI that enforces them (Calico/Cilium), and demos #4/#6 install extra
operators.

---

## The 6 controls

| # | Topic | Folder |
| - | ----- | ------ |
| 1 | Namespaces — "first step of security" | [`01-namespaces/`](01-namespaces/) |
| 2 | RBAC (ServiceAccount/Role/RoleBinding) | [`02-rbac/`](02-rbac/) |
| 3 | Network policies (restrict DB access) | [`03-network-policies/`](03-network-policies/) |
| 4 | Policy enforcement with **Kyverno** | [`04-kyverno/`](04-kyverno/) |
| 5 | Secrets | [`05-secrets/`](05-secrets/) |
| 6 | **External Secrets Operator** + Vault | [`06-external-secrets/`](06-external-secrets/) |

---

## #1 Namespaces
Namespaces isolate workloads and are the *scope* for RBAC, network policies, quotas, and secrets.
[`namespaces.yaml`](01-namespaces/namespaces.yaml) creates `dev`/`prod` and a `ResourceQuota`.
```bash
kubectl apply -f 01-namespaces/
```

## #2 RBAC
Grant **least privilege**. [`rbac.yaml`](02-rbac/rbac.yaml) gives the `developer` service account
read-only access to pods in `dev` — nothing else.
```bash
kubectl apply -f 02-rbac/
kubectl auth can-i list pods   --as=system:serviceaccount:dev:developer -n dev   # yes
kubectl auth can-i delete pods --as=system:serviceaccount:dev:developer -n dev   # no
kubectl auth can-i get secrets --as=system:serviceaccount:dev:developer -n dev   # no
```

## #3 Network policies
By default every pod can reach every other pod. Lock the DB down so **only the backend** can
reach it: [`network-policy.yaml`](03-network-policies/network-policy.yaml) applies a default-deny
plus an allow-from-backend rule.
```bash
kubectl apply -f 03-network-policies/sample-app.yaml
kubectl apply -f 03-network-policies/network-policy.yaml
kubectl -n dev exec deploy/backend  -- nc -zv db 5432   # allowed
kubectl -n dev exec deploy/frontend -- nc -zv db 5432   # blocked
```

## #4 Kyverno (policy enforcement)
Enforce org-wide compliance. [`disallow-latest-tag.yaml`](04-kyverno/disallow-latest-tag.yaml)
rejects any pod using the `:latest` tag (a moving target that breaks reproducibility and sneaks
in new CVEs).
```bash
kubectl create -f https://github.com/kyverno/kyverno/releases/latest/download/install.yaml
kubectl apply -f 04-kyverno/disallow-latest-tag.yaml
kubectl apply -f 04-kyverno/test-latest.yaml   # rejected: uses nginx:latest
```

## #5 Secrets
A Kubernetes Secret is **base64-encoded, not encrypted**. [`secret.yaml`](05-secrets/secret.yaml)
shows a Secret + a pod consuming it, and lists the real hardening steps:
1. Enable **encryption at rest** for etcd (KMS provider).
2. Restrict `get secrets` via RBAC (see #2).
3. Don't commit real Secret values to Git — use #6.
```bash
kubectl apply -f 05-secrets/secret.yaml
kubectl -n dev get secret db-credentials -o jsonpath='{.data.password}' | base64 -d   # readable!
```

## #6 External Secrets Operator + Vault
Store only a **reference** in Git; ESO pulls the real value from Vault into a native Secret at
runtime. [`external-secret.yaml`](06-external-secrets/external-secret.yaml) defines a `SecretStore`
(Vault) and an `ExternalSecret` (safe to commit — no secret values).
```bash
helm repo add external-secrets https://charts.external-secrets.io
helm install external-secrets external-secrets/external-secrets \
  -n external-secrets --create-namespace
# put the real value in Vault, then:
kubectl apply -f 06-external-secrets/external-secret.yaml
kubectl -n dev get secret db-credentials   # created by ESO from Vault
```

---

## Exercises
1. Add a Role that also allows `create` on configmaps and re-test `kubectl auth can-i`.
2. Change the network policy to also allow `frontend`, and confirm it can now reach the DB.
3. Flip the Kyverno policy to `validationFailureAction: Audit` and see the pod admitted but flagged.

## Key takeaways
- Security in Kubernetes is **layered**: namespace → RBAC → network → admission policy → secrets.
- Secrets are *not encrypted* by default — encrypt etcd and pull real values from Vault via ESO.
- Enforce standards automatically with **Kyverno** admission policies.

➡️ Next: **Part 6 — SCA, SAST & DAST**.
