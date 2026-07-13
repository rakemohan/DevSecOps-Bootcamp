"""Basic tests proving the SECURE app keeps working after remediation.

Run:  python -m pytest app/tests -q
"""
import os

os.environ.setdefault("DB_PASSWORD", "test-only-not-a-real-secret")

import importlib.util
import pathlib

_secure = pathlib.Path(__file__).resolve().parents[1] / "secure" / "app.py"
spec = importlib.util.spec_from_file_location("secure_app", _secure)
secure_app = importlib.util.module_from_spec(spec)
spec.loader.exec_module(secure_app)
client = secure_app.app.test_client()


def test_hash_is_sha256():
    resp = client.get("/hash?data=hello")
    assert "sha256" in resp.get_json()


def test_login_rejects_bad_username():
    resp = client.get("/login?username=" + "x';DROP TABLE users;--&password=y")
    assert resp.status_code == 400


def test_fetch_rejects_non_https():
    resp = client.get("/fetch?url=http://insecure.example")
    assert resp.status_code == 400


def test_ping_rejects_injection():
    resp = client.get("/ping?host=127.0.0.1 && whoami")
    assert resp.status_code == 400
