# Part 4 demo - SECURE Dockerfile.
# Applies three big wins from the episode:
#   1. MULTI-STAGE build: heavy build tooling stays in the "build" stage; only the app
#      is copied into the final image (~400 MB -> ~80 MB with slim, ~50 MB with distroless).
#   2. DISTROLESS final image: no apt, no shell, no package manager => far less attack surface.
#   3. NON-ROOT: the distroless :nonroot tag runs as an unprivileged user.
#
# Build:  docker build -f secure/Dockerfile -t demo-secure ./app
# The distroless entrypoint is already "node", so we just pass the script.

# ---- Stage 1: build (uses a slim image with npm available) ----
FROM node:20-slim AS build
WORKDIR /usr/src/app
COPY package.json ./
RUN npm install --omit=dev
COPY app.js ./

# ---- Stage 2: runtime (distroless, non-root, no shell/apt) ----
FROM gcr.io/distroless/nodejs20-debian12:nonroot
WORKDIR /usr/src/app
COPY --from=build /usr/src/app /usr/src/app

EXPOSE 3000
USER nonroot

# distroless nodejs entrypoint is "node", so CMD is just the script.
CMD ["app.js"]
