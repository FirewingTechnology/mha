import pytest
import asyncio
from fastapi.testclient import TestClient
from unittest.mock import patch, MagicMock, AsyncMock
import json
import hmac
import hashlib
import os
os.environ["SECRET_KEY"] = "test_secret_key"
os.environ["JWE_SECRET_KEY"] = "l3SysUyJ9sE4S_B1dkbAh6kF8VjiDYbxdC27UcA0QJUXCXmjLeOgBLMq5r_E2MEp6Dz0nHUExehCsQy9-uZzlQ=="
os.environ["SESSION_SECRET"] = "test_session_secret"
os.environ["RAZORPAY_KEY_ID"] = "test_rzp_key"
os.environ["RAZORPAY_KEY_SECRET"] = "test_secret"
from app.main import app
from app.utils.dependencies import get_current_user

# Dependency override
def override_get_current_user():
    return {"userId": "test_user_id", "roleUserId": "patient_123", "role": "user"}

@pytest.fixture(autouse=True)
def ensure_auth_override():
    app.dependency_overrides[get_current_user] = override_get_current_user
    yield
    app.dependency_overrides[get_current_user] = override_get_current_user

client = TestClient(app)

@pytest.fixture
def mock_db():
    with patch("app.services.payment_hardened_routes.db") as mock_db:
        # Default mock setups
        yield mock_db

@pytest.fixture
def mock_rzp():
    with patch("app.services.payment_hardened_routes._get_razorpay") as mock_get_rzp:
        rzp_client = MagicMock()
        mock_get_rzp.return_value = rzp_client
        yield rzp_client

@pytest.fixture
def mock_mongo_client():
    with patch("app.services.payment_hardened_routes.mongo_client") as mock_client:
        session = MagicMock()
        session.start_transaction = MagicMock()
        
        async def mock_start_session():
            class AsyncSessionContext:
                async def __aenter__(self):
                    return session
                async def __aexit__(self, exc_type, exc_val, exc_tb):
                    pass
            return AsyncSessionContext()
            
        mock_client.start_session = mock_start_session
        
        class AsyncTransactionContext:
            async def __aenter__(self):
                return None
            async def __aexit__(self, exc_type, exc_val, exc_tb):
                pass
                
        session.start_transaction.return_value = AsyncTransactionContext()
        yield mock_client

@pytest.mark.asyncio
async def test_invalid_signature():
    payload = {
        "razorpay_order_id": "order_123",
        "razorpay_payment_id": "pay_123",
        "razorpay_signature": "invalid_signature",
        "appointment_id": "app_1",
        "idempotency_key": "key_1"
    }
    response = client.post("/api/payments/verify-callback", json=payload)
    assert response.status_code == 401
    assert "Invalid Razorpay signature" in response.text

@pytest.mark.asyncio
async def test_amount_mismatch(mock_db, mock_rzp):
    import os
    import hmac
    import hashlib
    
    # Generate valid signature
    key_secret = "test_secret"
    os.environ["RAZORPAY_KEY_SECRET"] = key_secret
    
    order_id = "order_123"
    payment_id = "pay_123"
    
    sig = hmac.new(
        key_secret.encode("utf-8"),
        f"{order_id}|{payment_id}".encode("utf-8"),
        hashlib.sha256
    ).hexdigest()
    
    payload = {
        "razorpay_order_id": order_id,
        "razorpay_payment_id": payment_id,
        "razorpay_signature": sig,
        "appointment_id": "app_1",
        "idempotency_key": "key_2"
    }
    
    # Setup mock_db returns
    async def mock_find_one(query):
        return None
    mock_db["payments"].find_one.side_effect = mock_find_one
    
    async def mock_find_one_order(query):
        if "razorpay_order_id" in query:
            return {"user_id": "test_user_id", "amount_paise": 100000, "appointment_id": "app_1"} # 1000 INR
        if "appointment_id" in query:
            return {"patientId": "patient_123"}
        return None
    
    mock_db["razorpay_orders"].find_one.side_effect = mock_find_one_order
    mock_db["appointments"].find_one.side_effect = mock_find_one_order
    
    # Mock actual payment from razorpay as 500 INR
    mock_rzp.payment.fetch.return_value = {"amount": 50000}
    
    response = client.post("/api/payments/verify-callback", json=payload)
    assert response.status_code == 400
    assert "Payment amount mismatch" in response.text

@pytest.mark.asyncio
async def test_ownership_mismatch(mock_db, mock_rzp):
    import os
    import hmac
    import hashlib
    
    # Generate valid signature
    key_secret = "test_secret"
    os.environ["RAZORPAY_KEY_SECRET"] = key_secret
    
    order_id = "order_123"
    payment_id = "pay_123"
    
    sig = hmac.new(
        key_secret.encode("utf-8"),
        f"{order_id}|{payment_id}".encode("utf-8"),
        hashlib.sha256
    ).hexdigest()
    
    payload = {
        "razorpay_order_id": order_id,
        "razorpay_payment_id": payment_id,
        "razorpay_signature": sig,
        "appointment_id": "app_1",
        "idempotency_key": "key_3"
    }
    
    async def mock_find_one(query):
        return None
    mock_db["payments"].find_one.side_effect = mock_find_one
    
    async def mock_find_one_order(query):
        if "razorpay_order_id" in query:
            return {"user_id": "wrong_user_id", "amount_paise": 100000, "appointment_id": "app_1"} 
        return None
    
    mock_db["razorpay_orders"].find_one.side_effect = mock_find_one_order
    
    response = client.post("/api/payments/verify-callback", json=payload)
    assert response.status_code == 403
    assert "Order does not belong to this user" in response.text

@pytest.mark.asyncio
async def test_duplicate_callback(mock_db):
    import os
    import hmac
    import hashlib
    
    # Generate valid signature
    key_secret = "test_secret"
    os.environ["RAZORPAY_KEY_SECRET"] = key_secret
    
    order_id = "order_123"
    payment_id = "pay_123"
    
    sig = hmac.new(
        key_secret.encode("utf-8"),
        f"{order_id}|{payment_id}".encode("utf-8"),
        hashlib.sha256
    ).hexdigest()
    
    payload = {
        "razorpay_order_id": order_id,
        "razorpay_payment_id": payment_id,
        "razorpay_signature": sig,
        "appointment_id": "app_1",
        "idempotency_key": "key_4"
    }
    
    async def mock_find_one(query):
        if "idempotency_key" in query:
            return {"_id": "existing_id"}
    mock_db["payments"].find_one.side_effect = mock_find_one
    
    response = client.post("/api/payments/verify-callback", json=payload)
    assert response.status_code == 200
    assert response.json()["message"] == "Payment already processed."

@pytest.mark.asyncio
async def test_duplicate_refund(mock_db, mock_rzp):
    payload = {
        "razorpay_payment_id": "pay_123",
        "appointment_id": "app_1",
        "refund_idempotency_key": "ref_key_1",
        "reason": "user requested",
        "amount": 1000
    }
    
    async def mock_find_one(query):
        if "refund_idempotency_key" in query:
            return {"_id": "existing_refund_id"}
    mock_db["refunds"].find_one.side_effect = mock_find_one
    
    response = client.post("/api/payments/refund", json=payload)
    assert response.status_code == 200
    assert response.json()["message"] == "Refund already processed."

@pytest.mark.asyncio
async def test_transaction_rollback(mock_db, mock_rzp, mock_mongo_client):
    import os
    import hmac
    import hashlib
    
    key_secret = "test_secret"
    os.environ["RAZORPAY_KEY_SECRET"] = key_secret
    
    order_id = "order_123"
    payment_id = "pay_123"
    
    sig = hmac.new(
        key_secret.encode("utf-8"),
        f"{order_id}|{payment_id}".encode("utf-8"),
        hashlib.sha256
    ).hexdigest()
    
    payload = {
        "razorpay_order_id": order_id,
        "razorpay_payment_id": payment_id,
        "razorpay_signature": sig,
        "appointment_id": "app_1",
        "idempotency_key": "key_5"
    }
    
    async def mock_find_one(query):
        return None
    mock_db["payments"].find_one.side_effect = mock_find_one
    
    async def mock_find_one_order(query):
        if "razorpay_order_id" in query:
            return {"user_id": "test_user_id", "amount_paise": 50000, "appointment_id": "app_1"} 
        if "appointment_id" in query:
            return {"patientId": "patient_123"}
        return None
    
    mock_db["razorpay_orders"].find_one.side_effect = mock_find_one_order
    mock_db["appointments"].find_one.side_effect = mock_find_one_order
    
    mock_rzp.payment.fetch.return_value = {"amount": 50000, "currency": "INR"}
    
    # Simulate DB error during transaction
    async def mock_insert_one(*args, **kwargs):
        raise Exception("DB Error simulation")
    mock_db["payments"].insert_one.side_effect = mock_insert_one
    
    response = client.post("/api/payments/verify-callback", json=payload)
    assert response.status_code == 500
    assert "Payment transaction failed" in response.text


def test_razorpay_webhook_invalid_signature(mock_db):
    payload = json.dumps({"event": "payment.captured", "id": "evt_123"}).encode("utf-8")
    response = client.post(
        "/api/payments/razorpay-webhook",
        content=payload,
        headers={"Content-Type": "application/json", "X-Razorpay-Signature": "invalid_signature"}
    )
    assert response.status_code == 401
    assert "Invalid Razorpay webhook signature" in response.text


def test_razorpay_webhook_payment_captured_success(mock_db):
    secret = os.environ.get("RAZORPAY_WEBHOOK_SECRET") or os.environ.get("RAZORPAY_KEY_SECRET", "test_secret")
    event_dict = {
        "id": "evt_capture_999",
        "event": "payment.captured",
        "payload": {
            "payment": {
                "entity": {
                    "id": "pay_999",
                    "order_id": "order_999",
                    "amount": 50000,
                    "currency": "INR"
                }
            }
        }
    }
    raw_body = json.dumps(event_dict).encode("utf-8")
    valid_sig = hmac.new(secret.encode("utf-8"), raw_body, hashlib.sha256).hexdigest()

    async def mock_find_one(query):
        if "event_id" in query:
            return None
        if "razorpay_payment_id" in query:
            return None
        if "razorpay_order_id" in query:
            return {"user_id": "user_xyz", "type": "wallet_topup", "amount_paise": 50000}
        return None

    mock_db["processed_webhooks"].find_one.side_effect = mock_find_one
    mock_db["payments"].find_one.side_effect = mock_find_one
    mock_db["razorpay_orders"].find_one.side_effect = mock_find_one
    mock_db["processed_webhooks"].insert_one = AsyncMock(return_value=MagicMock())
    mock_db["payments"].insert_one = AsyncMock(return_value=MagicMock())
    mock_db["razorpay_orders"].update_one = AsyncMock(return_value=MagicMock())

    with patch("app.services.payment_hardened_routes.update_wallet_balance", new_callable=AsyncMock) as mock_wallet:
        response = client.post(
            "/api/payments/razorpay-webhook",
            content=raw_body,
            headers={"Content-Type": "application/json", "X-Razorpay-Signature": valid_sig}
        )
        assert response.status_code == 200
        assert response.json()["success"] is True
        mock_wallet.assert_called_once_with(
            user_id="user_xyz",
            amount=500.0,
            from_user_id="external",
            reason="Wallet Top-up via Razorpay Webhook pay_999"
        )


def test_razorpay_webhook_duplicate_event_idempotent(mock_db):
    secret = os.environ.get("RAZORPAY_WEBHOOK_SECRET") or os.environ.get("RAZORPAY_KEY_SECRET", "test_secret")
    event_dict = {"id": "evt_duplicate_1", "event": "payment.captured"}
    raw_body = json.dumps(event_dict).encode("utf-8")
    valid_sig = hmac.new(secret.encode("utf-8"), raw_body, hashlib.sha256).hexdigest()

    # Simulate already processed event
    mock_db["processed_webhooks"].find_one = AsyncMock(return_value={"event_id": "evt_duplicate_1"})

    with patch("app.services.payment_hardened_routes.update_wallet_balance", new_callable=AsyncMock) as mock_wallet:
        response = client.post(
            "/api/payments/razorpay-webhook",
            content=raw_body,
            headers={"Content-Type": "application/json", "X-Razorpay-Signature": valid_sig}
        )
        assert response.status_code == 200
        assert "already processed" in response.json()["message"]
        mock_wallet.assert_not_called()


def test_razorpay_webhook_already_captured_payment_prevents_double_credit(mock_db):
    secret = os.environ.get("RAZORPAY_WEBHOOK_SECRET") or os.environ.get("RAZORPAY_KEY_SECRET", "test_secret")
    event_dict = {
        "id": "evt_different_id",
        "event": "payment.captured",
        "payload": {
            "payment": {
                "entity": {"id": "pay_already_captured", "order_id": "order_123", "amount": 20000}
            }
        }
    }
    raw_body = json.dumps(event_dict).encode("utf-8")
    valid_sig = hmac.new(secret.encode("utf-8"), raw_body, hashlib.sha256).hexdigest()

    async def mock_find_one(query):
        if "event_id" in query:
            return None
        if "razorpay_payment_id" in query:
            return {"razorpay_payment_id": "pay_already_captured", "status": "captured"}
        return None

    mock_db["processed_webhooks"].find_one.side_effect = mock_find_one
    mock_db["payments"].find_one.side_effect = mock_find_one
    mock_db["processed_webhooks"].insert_one = AsyncMock(return_value=MagicMock())

    with patch("app.services.payment_hardened_routes.update_wallet_balance", new_callable=AsyncMock) as mock_wallet:
        response = client.post(
            "/api/payments/razorpay-webhook",
            content=raw_body,
            headers={"Content-Type": "application/json", "X-Razorpay-Signature": valid_sig}
        )
        assert response.status_code == 200
        assert "Payment already recorded. No double credit applied." in response.json()["message"]
        mock_wallet.assert_not_called()
