import pytest
import os
import json
from unittest.mock import patch, MagicMock, AsyncMock
from fastapi.testclient import TestClient
from bson import ObjectId

# Ensure secrets are loaded for test
os.environ["SECRET_KEY"] = "test_secret_key_at_least_32_characters_long"
os.environ["JWE_SECRET_KEY"] = "l3SysUyJ9sE4S_B1dkbAh6kF8VjiDYbxdC27UcA0QJUXCXmjLeOgBLMq5r_E2MEp6Dz0nHUExehCsQy9-uZzlQ=="
os.environ["SESSION_SECRET"] = "test_session_secret_32_characters_long"
os.environ["ENVIRONMENT"] = "development"

from app.main import app
from app.utils.constants import hash_password
from app.utils.jwt_tokens import create_access_token, create_refresh_token
from app.utils.dependencies import get_current_user

client = TestClient(app)

@pytest.fixture
def mock_admin_user():
    admin_id = ObjectId()
    return {
        "_id": admin_id,
        "email": "founder@nivara.in",
        "username": "founder",
        "password": hash_password("ExecutivePass123"),
        "role": "admin",
        "isApproved": True,
        "isActive": True,
        "refreshToken": None
    }

def test_founder_login_success(mock_admin_user):
    with patch("app.services.login_routes.admin_collection.find_one", new_callable=AsyncMock) as mock_find, \
         patch("app.services.login_routes.admin_collection.update_one", new_callable=AsyncMock) as mock_update, \
         patch("app.services.login_routes.sessions_collection.insert_one", new_callable=AsyncMock) as mock_insert:
        
        mock_find.return_value = mock_admin_user
        mock_update.return_value = MagicMock(matched_count=1)
        mock_insert.return_value = MagicMock(inserted_id="session_123")

        response = client.post(
            "/api/login",
            json={"role": "admin", "username": "founder@nivara.in", "password": "ExecutivePass123"}
        )
        assert response.status_code == 200
        data = response.json()
        assert data["success"] is True
        assert "accessToken" in data["data"]
        assert "refreshToken" in data["data"]
        assert isinstance(data["data"]["accessToken"], str)
        assert isinstance(data["data"]["refreshToken"], str)
        assert data["data"]["role"] == "admin"

def test_founder_login_invalid_password(mock_admin_user):
    with patch("app.services.login_routes.admin_collection.find_one", new_callable=AsyncMock) as mock_find, \
         patch("app.services.login_routes.admin_collection.update_one", new_callable=AsyncMock):
        
        mock_find.return_value = mock_admin_user

        response = client.post(
            "/api/login",
            json={"role": "admin", "username": "founder@nivara.in", "password": "WrongPassword"}
        )
        assert response.status_code == 401

def test_founder_business_health_authorization():
    # 1. Admin access succeeds
    def override_admin():
        return {"userId": "admin_123", "role": "admin"}

    app.dependency_overrides[get_current_user] = override_admin

    with patch("app.services.admin_founder_ai_routes.get_openai_client", return_value=None), \
         patch("app.services.admin_founder_ai_routes.payment_collection.aggregate") as mock_agg, \
         patch("app.services.admin_founder_ai_routes.patient_collection.count_documents", new_callable=AsyncMock) as mock_pt_count, \
         patch("app.services.admin_founder_ai_routes.appointment_collection.count_documents", new_callable=AsyncMock) as mock_appt_count, \
         patch("app.utils.cache.redis_manager.get_client", new_callable=AsyncMock) as mock_redis:
        
        mock_cursor = MagicMock()
        mock_cursor.to_list = AsyncMock(return_value=[{"total": 50000}])
        mock_agg.return_value = mock_cursor
        mock_pt_count.return_value = 120
        mock_appt_count.return_value = 340
        mock_redis.return_value.get = AsyncMock(return_value=None)
        mock_redis.return_value.setex = AsyncMock(return_value=True)

        resp_admin = client.get("/api/admin/ai/business-health")
        assert resp_admin.status_code == 200
        assert resp_admin.json()["success"] is True

    # 2. Patient / non-admin is forbidden (403)
    def override_patient():
        return {"userId": "pt_123", "role": "user"}

    app.dependency_overrides[get_current_user] = override_patient
    resp_patient = client.get("/api/admin/ai/business-health")
    assert resp_patient.status_code == 403
    assert "Super Admin" in str(resp_patient.json())

    app.dependency_overrides.pop(get_current_user, None)

def test_founder_os_metrics_authorization():
    # 1. Admin access succeeds
    def override_admin():
        return {"userId": "admin_123", "role": "admin"}

    app.dependency_overrides[get_current_user] = override_admin

    with patch("app.services.founder_os_routes.db") as mock_db:
        mock_db["organizations"].count_documents = AsyncMock(return_value=5)
        
        mock_cursor = MagicMock()
        mock_cursor.to_list = AsyncMock(return_value=[{"totalRevenue": 250000}])
        mock_db["live_sessions"].aggregate.return_value = mock_cursor

        mock_tenant_cursor = MagicMock()
        mock_tenant_cursor.to_list = AsyncMock(return_value=[{"_id": "tenant_1", "totalUsers": 20}])
        mock_db["users"].aggregate.return_value = mock_tenant_cursor

        resp_admin = client.get("/api/founder-os/metrics")
        assert resp_admin.status_code == 200
        data = resp_admin.json()
        assert data["success"] is True
        assert data["metrics"]["totalActiveTenants"] == 5

    # 2. Non-admin is forbidden (403)
    def override_counselor():
        return {"userId": "counselor_123", "role": "counselor"}

    app.dependency_overrides[get_current_user] = override_counselor
    resp_counselor = client.get("/api/founder-os/metrics")
    assert resp_counselor.status_code == 403

    app.dependency_overrides.pop(get_current_user, None)

def test_token_refresh_flow():
    admin_id = str(ObjectId())
    token_payload = {"userId": admin_id, "role": "admin"}
    refresh_token = create_refresh_token(token_payload)

    mock_admin_doc = {
        "_id": ObjectId(admin_id),
        "role": "admin",
        "refreshToken": refresh_token
    }

    with patch("app.services.auth_routes.admin_collection.find_one", new_callable=AsyncMock) as mock_find:
        mock_find.return_value = mock_admin_doc
        response = client.post(
            "/api/token/refresh",
            json={"refreshToken": refresh_token}
        )
        assert response.status_code == 200
        data = response.json()
        assert data["success"] is True
        assert "access_token" in data["data"]
        assert isinstance(data["data"]["access_token"], str)
