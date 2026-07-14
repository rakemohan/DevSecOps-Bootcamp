#!/usr/bin/env bash
# SAST with SonarQube (matches the video's demo).
#
# This spins up a local SonarQube server in Docker, then runs the
# sonar-scanner CLI against the vulnerable app.
#
# Prereqs: Docker running, and sonar-scanner CLI installed
#   (https://docs.sonarsource.com/sonarqube/latest/analyzing-source-code/scanners/sonarscanner/)
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Starting SonarQube (http://localhost:9000, first boot ~1-2 min)"
docker run -d --name sonarqube -p 9000:9000 sonarqube:lts-community || \
  docker start sonarqube

cat <<'EOF'

Next steps (manual, one-time):
  1. Open http://localhost:9000  (default login: admin / admin, then change password).
  2. Create a project manually -> project key: devsecops-zero-to-hero
  3. Generate an analysis token (My Account -> Security -> Generate Token).
  4. Run the scanner from THIS folder:

       sonar-scanner \
         -Dproject.settings=sonar-project.properties \
         -Dsonar.login=<YOUR_TOKEN>

  5. Back in the UI you should see findings:
       - Hard-coded secret (SECRET_KEY)
       - SQL injection in /user
       - Dangerous eval() in /calc
       - debug=True / bind 0.0.0.0

To tear down:  docker rm -f sonarqube
EOF
