# SECURE Dockerfile - multi-stage build, non-root, distroless runtime.
# Build:  docker build -t secure-app:latest -f containers/secure/Dockerfile .
# Scan:   trivy image secure-app:latest   (should have far fewer/zero HIGH+CRITICAL)
# Sign:   cosign sign secure-app:latest    (supply-chain: image signing)

# ---- Stage 1: build dependencies into an isolated layer --------------------
FROM python:3.12-slim AS build
WORKDIR /app
COPY app/requirements.txt .
# Pinned deps installed into a venv we copy forward; no build tools in runtime
RUN python -m venv /venv \
    && /venv/bin/pip install --no-cache-dir --upgrade pip \
    && /venv/bin/pip install --no-cache-dir -r requirements.txt

COPY app/secure /app/secure

# ---- Stage 2: minimal distroless runtime -----------------------------------
# Distroless = no shell, no package manager -> tiny attack surface
FROM gcr.io/distroless/python3-debian12:nonroot

WORKDIR /app
COPY --from=build /venv /venv
COPY --from=build /app/secure /app/secure

# Run as an unprivileged, non-root user (provided by the :nonroot image)
USER nonroot
ENV PATH="/venv/bin:$PATH"

# Secrets are injected at runtime (Key Vault / env), never baked into the image
EXPOSE 5000
ENTRYPOINT ["/venv/bin/python", "/app/secure/app.py"]
