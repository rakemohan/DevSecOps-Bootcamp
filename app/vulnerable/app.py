"""
INTENTIONALLY VULNERABLE Flask application.

⚠️  DO NOT DEPLOY. Every function below demonstrates a common security flaw so it
    can be detected (Bandit / Semgrep / Gitleaks) and remediated in the labs.

Vulnerability index (see ../secure/app.py for the fixed version):
    1.  Hardcoded password
    2.  Hardcoded API key / secret in source
    3.  SQL injection
    4.  Command injection
    5.  Weak cryptography (MD5)
    6.  Logging sensitive information
    7.  Insecure deserialization (pickle / yaml.load)
    8.  Missing input validation
    9.  Insecure dependency usage (verify=False)
    10. Debug mode + binding to all interfaces
"""

import hashlib
import logging
import os
import pickle
import sqlite3
import subprocess

import requests
import yaml
from flask import Flask, request

app = Flask(__name__)
logging.basicConfig(level=logging.DEBUG)

# 1 + 2. Hardcoded credentials / secrets in source code  ------------------------
DB_PASSWORD = "SuperSecret123!"                       # VULN: hardcoded password
AWS_API_KEY = "AKIAIOSFODNN7EXAMPLE"                  # VULN: hardcoded API key
STRIPE_SECRET = "sk_live_51H8xExampleSecretKeyValue"  # VULN: secret in source


@app.route("/login")
def login():
    # 3. SQL injection: user input concatenated straight into the query --------
    username = request.args.get("username", "")
    password = request.args.get("password", "")
    conn = sqlite3.connect("users.db")
    query = "SELECT * FROM users WHERE name = '%s' AND pwd = '%s'" % (username, password)
    rows = conn.execute(query).fetchall()  # VULN: SQL injection

    # 6. Logging sensitive information ----------------------------------------
    logging.info("Login attempt user=%s password=%s", username, password)  # VULN
    return {"authenticated": bool(rows)}


@app.route("/ping")
def ping():
    # 4 + 8. Command injection + missing input validation ---------------------
    host = request.args.get("host", "")
    # VULN: unvalidated user input passed to a shell
    result = subprocess.check_output("ping -n 1 " + host, shell=True)
    return {"output": result.decode(errors="ignore")}


@app.route("/hash")
def weak_hash():
    # 5. Weak cryptography ----------------------------------------------------
    data = request.args.get("data", "")
    digest = hashlib.md5(data.encode()).hexdigest()  # VULN: MD5 is broken
    return {"md5": digest}


@app.route("/load", methods=["POST"])
def load():
    # 7. Insecure deserialization ---------------------------------------------
    blob = request.get_data()
    obj = pickle.loads(blob)          # VULN: arbitrary code execution
    cfg = yaml.load(blob, Loader=yaml.Loader) if not obj else obj  # VULN: yaml.Loader
    return {"loaded": str(cfg)}


@app.route("/fetch")
def fetch():
    # 9. Insecure dependency usage: TLS verification disabled -----------------
    url = request.args.get("url", "https://example.com")
    resp = requests.get(url, verify=False)  # VULN: disables cert validation
    return {"status": resp.status_code}


if __name__ == "__main__":
    # 10. Debug mode on + listening on all interfaces -------------------------
    app.run(host="0.0.0.0", port=5000, debug=True)  # VULN: debug + 0.0.0.0
