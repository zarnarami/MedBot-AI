from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)


def test_health_endpoint():
    response = client.get("/health")
    assert response.status_code == 200
    data = response.json()
    assert data["status"] == "ok"
    assert "firebase_configured" in data
    assert "ai_configured" in data


def test_protected_endpoint_requires_auth():
    response = client.get("/api/v1/users/me")
    assert response.status_code == 401


def test_admin_endpoint_requires_auth():
    response = client.get("/api/v1/admin/overview")
    assert response.status_code == 401
