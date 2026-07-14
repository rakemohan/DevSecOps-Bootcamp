# Multi-stage, hardened backend image (lessons from Part 4).
FROM node:20-slim AS build
WORKDIR /app
COPY package.json ./
RUN npm install --omit=dev

FROM gcr.io/distroless/nodejs20-debian12
WORKDIR /app
COPY --from=build /app/node_modules ./node_modules
COPY server.js ./
USER 1000
EXPOSE 3000
CMD ["server.js"]
