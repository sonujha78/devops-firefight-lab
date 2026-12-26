import psycopg
from fastapi.testclient import TestClient

import main

client = TestClient(main.app)


def test_health():
    assert client.get("/health").status_code == 200


def test_bad_release_fails_health(monkeypatch):
    monkeypatch.setenv("FAIL_HEALTH", "true")
    assert client.get("/health").status_code == 500


def test_ready_reports_database_down(monkeypatch):
    def broken():
        raise psycopg.OperationalError("down")

    monkeypatch.setattr(main, "connect", broken)
    assert client.get("/ready").status_code == 503


def test_rejects_invalid_order():
    assert client.post("/orders", json={"customer": "a", "amount": -1}).status_code == 422


def test_chaos_is_disabled_by_default(monkeypatch):
    monkeypatch.delenv("CHAOS_ENABLED", raising=False)
    assert client.post("/chaos/cpu").status_code == 404
