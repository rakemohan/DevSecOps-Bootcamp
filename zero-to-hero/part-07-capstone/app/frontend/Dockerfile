# Nginx serving the static frontend + reverse-proxying /api to the backend.
# nginx-unprivileged runs as non-root and listens on 8080 by default.
FROM nginxinc/nginx-unprivileged:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY index.html /usr/share/nginx/html/index.html
EXPOSE 8080
