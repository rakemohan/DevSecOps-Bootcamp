"""
Part 6 demo app - a deliberately VULNERABLE Flask app.
It contains issues that each tool is meant to catch:
  * SAST  (SonarQube/Bandit): hard-coded secret, SQL injection, use of eval, debug=True.
  * SCA   (pip-audit): pinned-old, vulnerable dependencies in requirements.txt.
  * DAST  (OWASP ZAP): run it and scan the live endpoints.

WARNING: intentionally insecure. Run only in a throwaway lab.
"""
import sqlite3
from flask import Flask, request

app = Flask(__name__)

# SAST issue: hard-coded secret / credential.
SECRET_KEY = "super-secret-hardcoded-key-123"
app.config["SECRET_KEY"] = SECRET_KEY


@app.route("/")
def index():
    return "DevSecOps Zero to Hero - vulnerable demo app\n"


@app.route("/user")
def get_user():
    # SAST issue: SQL injection - user input concatenated into the query.
    user_id = request.args.get("id", "1")
    conn = sqlite3.connect(":memory:")
    cur = conn.cursor()
    query = "SELECT * FROM users WHERE id = " + user_id  # noqa: S608
    try:
        cur.execute(query)
    except Exception as exc:  # noqa: BLE001
        return f"query was: {query} ({exc})\n"
    return "ok\n"


@app.route("/calc")
def calc():
    # SAST issue: eval on untrusted input (remote code execution).
    expr = request.args.get("expr", "1+1")
    return str(eval(expr)) + "\n"  # noqa: S307


if __name__ == "__main__":
    # SAST issue: debug=True and binding to all interfaces.
    app.run(host="0.0.0.0", port=5000, debug=True)  # noqa: S104,S201
