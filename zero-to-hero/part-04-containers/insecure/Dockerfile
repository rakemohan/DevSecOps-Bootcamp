# Part 4 demo - INSECURE Dockerfile.
# Problems (deliberate):
#   - Full "fat" base image (~400 MB) with apt, shells, and many system binaries.
#   - Runs as ROOT (the default). A container escape => root on the host Docker daemon.
#   - No .dockerignore, so .git/.env/node_modules can leak into the image.
#
# Build:  docker build -f insecure/Dockerfile -t demo-insecure ./app
# Inspect user: docker run --rm demo-insecure id      # -> uid=0(root)

FROM node:20

WORKDIR /usr/src/app

COPY . .

RUN npm install --omit=dev || true

EXPOSE 3000

# No USER instruction => container runs as root.
CMD ["node", "app.js"]
