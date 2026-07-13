# Container Security Lab

Build both images, scan them, and compare the results.

## Images

| | Insecure | Secure |
|-|----------|--------|
| Dockerfile | `insecure/Dockerfile` | `secure/Dockerfile` |
| Base | `python:3.7` (fat, outdated) | `distroless/python3` (minimal) |
| User | root (uid 0) | `nonroot` |
| Secrets | baked into image | injected at runtime |
| Build | single stage | multi-stage |

## Vulnerabilities demonstrated (insecure image)

- Running as **root**
- **Embedded secret** (`ENV API_TOKEN=...`) recoverable via `docker history`
- **Outdated base image** with known CVEs
- Broad **exposed ports** / large attack surface
- Potential **privilege escalation**
- **No image signing**

## Secure techniques

- Distroless base image (no shell / package manager)
- Non-root `USER`
- Multi-stage build (no build tooling in runtime layer)
- Minimal attack surface, pinned dependencies
- Image signing with **cosign**

## Scan & compare

```bash
docker build -t insecure-app -f containers/insecure/Dockerfile .
docker build -t secure-app   -f containers/secure/Dockerfile .

# Vulnerability scanning
trivy image insecure-app
trivy image secure-app
grype insecure-app
docker scout cves insecure-app     # Docker Scout free tier

# Prove the secret leaks from the insecure image
docker history --no-trunc insecure-app | Select-String API_TOKEN

# Generate an SBOM (supply-chain)
syft secure-app -o spdx-json > sbom.spdx.json

# Sign the secure image (keyless)
cosign sign secure-app
```

## Expected outcome

The insecure image shows many HIGH/CRITICAL CVEs and a recoverable secret. The secure image
is dramatically smaller with few/zero HIGH+CRITICAL findings and a verifiable signature.
