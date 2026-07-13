# INSECURE Dockerfile - container security lab. DO NOT use in production.
# Scan with:  trivy image insecure-app:latest   |   grype insecure-app:latest

# VULN: outdated, full "fat" base image with a large attack surface
FROM python:3.7

# VULN: embedded secret baked into an image layer (recoverable via docker history)
ENV API_TOKEN="sk_live_abc123_hardcoded_secret"

WORKDIR /app
COPY . /app

# VULN: installs without pinning; runs as root by default
RUN pip install flask requests

# VULN: broad port exposure, app runs as root
EXPOSE 5000

# VULN: no USER directive -> container runs as root (uid 0)
CMD ["python", "vulnerable/app.py"]
