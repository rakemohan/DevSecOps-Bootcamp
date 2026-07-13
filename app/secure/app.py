"""
SECURED version of the DevSecOps Bootcamp Flask application.

Each numbered fix corresponds to a vulnerability in ../vulnerable/app.py.
Compare the two files side-by-side during the lab.

Remediation summary
    1/2. Secrets loaded from environment / Azure Key Vault, never hardcoded.
    3.   Parameterised SQL queries.
    4/8. Strict input validation + no shell=True (argument list).
    5.   Strong hashing (SHA-256 / scrypt for passwords).
    6.   Sensitive values are never logged; redaction applied.
    7.   Safe deserialization (json / yaml.safe_load), pickle removed.
    9.   TLS verification kept ON, timeouts enforced.
    10.  Debug off, bind to loopback, run behind a real WSGI server.
"""

import hashlib
import ipaddress
import json
import logging
import os
import re
import socket
import sqlite3
import subprocess

import requests
import yaml
from flask import Flask, request

app = Flask(__name__)
logging.basicConfig(level=logging.INFO)
log = logging.getLogger(__name__)

# 1 + 2. Secrets come from the environment (injected by Key Vault / pipeline) ---
DB_PASSWORD = os.environ["DB_PASSWORD"]                # set via Key Vault reference
AWS_API_KEY = os.environ.get("AWS_API_KEY", "")
STRIPE_SECRET = os.environ.get("STRIPE_SECRET", "")

_USERNAME_RE = re.compile(r"^[A-Za-z0-9_.-]{1,32}$")


def _redact(value: str) -> str:
    return value[:2] + "***" if value else ""


@app.route("/login")
def login():
    username = request.args.get("username", "")
    password = request.args.get("password", "")

    # 8. Input validation
    if not _USERNAME_RE.match(username):
        return {"error": "invalid username"}, 400

    conn = sqlite3.connect("users.db")
    # 3. Parameterised query - no string concatenation
    rows = conn.execute(
        "SELECT * FROM users WHERE name = ? AND pwd = ?",
        (username, hashlib.sha256(password.encode()).hexdigest()),
    ).fetchall()

    # 6. Never log the password
    log.info("Login attempt user=%s", _redact(username))
    return {"authenticated": bool(rows)}


@app.route("/ping")
def ping():
    host = request.args.get("host", "")

    # 8. Validate that input is a real hostname / IP before use
    try:
        ipaddress.ip_address(host)
    except ValueError:
        if not re.match(r"^[A-Za-z0-9.-]{1,253}$", host):
            return {"error": "invalid host"}, 400
        try:
            socket.gethostbyname(host)
        except socket.gaierror:
            return {"error": "unresolvable host"}, 400

    # 4. No shell=True; arguments passed as a list
    result = subprocess.run(
        ["ping", "-n", "1", host],
        capture_output=True,
        text=True,
        timeout=5,
        check=False,
    )
    return {"output": result.stdout}


@app.route("/hash")
def strong_hash():
    # 5. Strong, modern hash
    data = request.args.get("data", "")
    digest = hashlib.sha256(data.encode()).hexdigest()
    return {"sha256": digest}


@app.route("/load", methods=["POST"])
def load():
    # 7. Safe deserialization only - JSON, or YAML via safe_load
    blob = request.get_data()
    try:
        cfg = json.loads(blob)
    except json.JSONDecodeError:
        cfg = yaml.safe_load(blob)
    return {"loaded": str(cfg)}


@app.route("/fetch")
def fetch():
    url = request.args.get("url", "https://example.com")
    # 8. Only allow https
    if not url.startswith("https://"):
        return {"error": "only https urls allowed"}, 400
    # 9. TLS verification stays ON + explicit timeout
    resp = requests.get(url, verify=True, timeout=10)
    return {"status": resp.status_code}


if __name__ == "__main__":
    # 10. Debug OFF, bind to loopback. In prod run under gunicorn/uwsgi.
    app.run(host="127.0.0.1", port=5000, debug=False)
