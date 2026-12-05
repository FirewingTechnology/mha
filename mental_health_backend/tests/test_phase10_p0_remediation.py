import math
from datetime import datetime, timedelta, timezone
from unittest.mock import AsyncMock, MagicMock, patch

import pytest
from bson import ObjectId
from fastapi import HTTPException
from fastapi.testclient import TestClient

from app.main import app
from app.utils.dependencies import get_current_user, get_admin_user, require_roles
from app.services.wallet_service import validate_monetary_amount, update_wallet_balance
from app.db.dual_write.inverse_sync_manager import InverseSyncManager
from app.db.mongo_outbox.mongo_outbox_worker import MongoOutboxWorker
from app.db.mongo_outbox.outbox_manager import MongoOutboxManager


@pytest.fixture(autouse=True)
def reset_overrides():
    yield
    app.dependency_overrides.clear()


# ─────────────────────────────────────────────────────────────────────────────
# STAGE 1: Wallet Security & Holds
# ─────────────────────────────────────────────────────────────────────────────
def test_validate_monetary_amount_rejects_invalid_inputs():
    assert validate_monetary_amount(100.50) == 10050
    assert validate_monetary_amount(0, allow_zero=True) == 0

    for bad in (-10, 0, -0.01, float("nan"), float("inf"), True, 10_000_001, 1.234):
        with pytest.raises(ValueError):
            validate_monetary_amount(bad)  # type: ignore[arg-type]


@pytest.mark.asyncio
async def test_update_wallet_balance_fails_closed_on_redis_lock_failure():
    mock_lock = MagicMock()
    mock_lock.acquire = AsyncMock(return_value=False)
    mock_redis = MagicMock()
    mock_redis.lock.return_value = mock_lock

    with patch("app.services.wallet_service.redis_manager.get_client", AsyncMock(return_value=mock_redis)):
        with pytest.raises(RuntimeError, match="lock"):
            await update_wallet_balance("user_1", 50.0)


def test_wallet_hold_rejects_negative_amount_and_idor():
    client = TestClient(app)
    app.dependency_overrides[get_current_user] = lambda: {"userId": "user_A", "role": "user"}

    # Negative reserve rejected
    res = client.post("/wallet/holds/reserve?amount=-500&reason=hack&reference_id=ref1")
    assert res.status_code == 400

    # Zero reserve rejected
    res0 = client.post("/wallet/holds/reserve?amount=0&reason=hack&reference_id=ref1")
    assert res0.status_code == 400

    # Cross-user release rejected (403)
    hold_oid = ObjectId()
    with patch("app.services.wallet_hold_routes.wallet_holds_collection") as mock_holds, \
         patch("app.services.wallet_hold_routes.get_user_id_aliases", AsyncMock(return_value=["user_A"])):
        mock_holds.find_one = AsyncMock(return_value={"_id": hold_oid, "userId": "user_B", "amount": 100.0, "status": "reserved"})
        res_rel = client.post(f"/wallet/holds/release/{hold_oid}")
        assert res_rel.status_code == 403

        # Negative actual_amount on consume rejected (400)
        res_con = client.post(f"/wallet/holds/consume/{hold_oid}?actual_amount=-10")
        assert res_con.status_code == 400


def test_wallet_hold_prevents_double_release():
    client = TestClient(app)
    app.dependency_overrides[get_current_user] = lambda: {"userId": "user_A", "role": "user"}
    hold_oid = ObjectId()
    with patch("app.services.wallet_hold_routes.wallet_holds_collection") as mock_holds, \
         patch("app.services.wallet_hold_routes.get_user_id_aliases", AsyncMock(return_value=["user_A"])):
        mock_holds.find_one = AsyncMock(return_value={"_id": hold_oid, "userId": "user_A", "amount": 100.0, "status": "released"})
        mock_holds.find_one_and_update = AsyncMock(return_value=None)
        res = client.post(f"/wallet/holds/release/{hold_oid}")
        assert res.status_code == 400


# ─────────────────────────────────────────────────────────────────────────────
# STAGES 2 & 3: Razorpay Payment Idempotency & Refund Authorization
# ─────────────────────────────────────────────────────────────────────────────
def test_refund_rejects_non_admin_and_duplicate_refund():
    client = TestClient(app)
    app.dependency_overrides[get_current_user] = lambda: {"userId": "user_A", "role": "user"}

    payload = {
        "razorpay_payment_id": "pay_123",
        "appointment_id": "appt_1",
        "refund_idempotency_key": "ref_k1",
        "reason": "self refund attempt",
    }

    refunds_col = MagicMock()
    refunds_col.find_one = AsyncMock(return_value=None)
    payments_col = MagicMock()
    payments_col.find_one = AsyncMock(return_value={"razorpay_payment_id": "pay_123", "user_id": "user_A", "status": "captured", "amount_paise": 50000})
    payments_col.update_one = AsyncMock(return_value=MagicMock(modified_count=1))

    with patch("app.services.payment_hardened_routes._get_razorpay", return_value=MagicMock()), \
         patch("app.services.payment_hardened_routes.db") as mock_db, \
         patch("app.services.payment_hardened_routes.log_security_event", AsyncMock()):
        mock_db.__getitem__.side_effect = {"refunds": refunds_col, "payments": payments_col}.__getitem__

        # Patient self-refund blocked (403)
        res = client.post("/api/payments/refund", json=payload)
        assert res.status_code == 403

        # Doctor cross-user refund blocked (403)
        app.dependency_overrides[get_current_user] = lambda: {"userId": "doc_1", "role": "doctor"}
        res_doc = client.post("/api/payments/refund", json=payload)
        assert res_doc.status_code == 403

        # Admin attempting refund on already-refunded payment blocked (409)
        app.dependency_overrides[get_current_user] = lambda: {"userId": "admin_1", "role": "admin"}
        payments_col.find_one = AsyncMock(return_value={"razorpay_payment_id": "pay_123", "user_id": "user_A", "status": "refunded", "amount_paise": 50000})
        res_dup = client.post("/api/payments/refund", json=payload)
        assert res_dup.status_code == 409


# ─────────────────────────────────────────────────────────────────────────────
# STAGE 4: Appointment Access Control
# ─────────────────────────────────────────────────────────────────────────────
def test_appointment_reschedule_and_delete_require_auth_and_ownership():
    client = TestClient(app)

    # Unauthenticated reschedule & delete must return 401
    r1 = client.put("/api/appointments/appt_1/reschedule", json={"newDate": "2026-12-20", "newStartTime": "10:00", "newEndTime": "10:30"})
    assert r1.status_code == 401
    r2 = client.delete("/api/appointments/appt_1")
    assert r2.status_code == 401

    # Patient B cannot reschedule or delete Patient A's appointment (403)
    app.dependency_overrides[get_current_user] = lambda: {"userId": "patient_B", "role": "user"}
    with patch("app.services.appointment_routes.appointment_collection") as mock_appts:
        mock_appts.find_one = AsyncMock(return_value={"appointment_id": "appt_1", "patientId": "patient_A", "doctorId": "doc_1", "status": "PENDING"})
        r3 = client.put("/api/appointments/appt_1/reschedule", json={"newDate": "2026-12-20", "newStartTime": "10:00", "newEndTime": "10:30"})
        assert r3.status_code == 403
        r4 = client.delete("/api/appointments/appt_1")
        assert r4.status_code == 403


# ─────────────────────────────────────────────────────────────────────────────
# STAGE 5: Settlement Ledger Direction & Atomic Approval
# ─────────────────────────────────────────────────────────────────────────────
@pytest.mark.asyncio
async def test_settlement_approve_records_debit_direction_and_prevents_double_approval():
    client = TestClient(app)
    app.dependency_overrides[get_admin_user] = lambda: {"userId": "admin_1", "email": "admin@nivara.in", "role": "admin"}
    s_oid = ObjectId()

    with patch("app.services.settlement_routes.settlements_collection") as mock_settle, \
         patch("app.services.settlement_routes.db") as mock_db:
        mock_settle.find_one_and_update = AsyncMock(return_value={"_id": s_oid, "professionalId": "doc_1", "amount": 500.0, "status": "processing"})
        mock_settle.update_one = AsyncMock()
        mock_db["wallet"].find_one_and_update = AsyncMock(return_value={"userId": "doc_1", "balance": 0.0})
        mock_db["wallet_transactions"].insert_one = AsyncMock()

        res = client.put(f"/api/settlements/admin/approve/{s_oid}?transaction_id=TXN_1")
        assert res.status_code == 200
        inserted = mock_db["wallet_transactions"].insert_one.call_args[0][0]
        assert inserted["fromUserId"] == "doc_1"
        assert inserted["toUserId"] == "ADMIN_SYSTEM"
        assert inserted["direction"] == "DEBIT"

        # Duplicate approval fails atomically
        mock_settle.find_one_and_update = AsyncMock(return_value=None)
        mock_settle.find_one = AsyncMock(return_value={"_id": s_oid, "status": "completed"})
        res2 = client.put(f"/api/settlements/admin/approve/{s_oid}?transaction_id=TXN_1")
        assert res2.status_code == 400


# ─────────────────────────────────────────────────────────────────────────────
# STAGE 6: Unauthenticated Debug & Profile Endpoints
# ─────────────────────────────────────────────────────────────────────────────
def test_debug_profile_call_summary_require_auth_and_ownership():
    client = TestClient(app)

    assert client.delete("/api/auth/google/debug/clear_states").status_code == 401
    assert client.put("/api/patient/complete-profile/patient_A", json={"lastName": "X"}).status_code == 401
    assert client.get("/api/wallet/call?session_id=s1").status_code == 401
    assert client.get("/api/ai/consultation/summary/s1").status_code == 401

    app.dependency_overrides[get_current_user] = lambda: {"userId": "patient_B", "role": "user", "db_user": {"patientId": "patient_B"}}
    assert client.put("/api/patient/complete-profile/patient_A", json={"lastName": "X"}).status_code == 403

    with patch("app.services.ai_consultation_routes.session_summaries_collection") as mock_sum:
        mock_sum.find_one = AsyncMock(return_value={"_id": ObjectId(), "sessionId": "s1", "userId": "patient_A", "expertId": "doc_1"})
        assert client.get("/api/ai/consultation/summary/s1").status_code == 403


# ─────────────────────────────────────────────────────────────────────────────
# STAGE 7: Session Revocation & Tenant Isolation
# ─────────────────────────────────────────────────────────────────────────────
@pytest.mark.asyncio
async def test_auth_guard_rejects_revoked_session_and_spoofed_tenant():
    from app.utils.auth_guard import get_current_user as real_get_current_user

    mock_request = MagicMock()
    mock_request.headers = {"X-Tenant-ID": "org_evil"}
    creds = MagicMock()
    creds.credentials = "dummy_token"
    decoded_payload = {"userId": "user_1", "role": "user", "exp": (datetime.now(timezone.utc) + timedelta(minutes=15)).timestamp()}

    with patch("app.utils.auth_guard.decrypt_token", return_value=decoded_payload), \
         patch("app.utils.auth_guard.db") as mock_db, \
         patch("app.database.mongo.sessions_collection") as mock_sess:
        mock_db.__getitem__.return_value.find_one = AsyncMock(return_value={"_id": ObjectId(), "userId": "user_1", "tenantId": "org_real"})
        # 1. Revoked session -> 401
        mock_sess.find_one = AsyncMock(return_value=None)
        with pytest.raises(HTTPException) as exc1:
            await real_get_current_user(mock_request, creds)
        assert exc1.value.status_code == 401

        # 2. Active session with spoofed X-Tenant-ID -> 403
        mock_sess.find_one = AsyncMock(return_value={"userId": "user_1", "isActive": True})
        with pytest.raises(HTTPException) as exc2:
            await real_get_current_user(mock_request, creds)
        assert exc2.value.status_code == 403


# ─────────────────────────────────────────────────────────────────────────────
# STAGE 8: Inverse Sync & Outbox Recovery
# ─────────────────────────────────────────────────────────────────────────────
@pytest.mark.asyncio
async def test_inverse_sync_uses_singular_wallet_and_outbox_recovers_stale():
    mock_mongo = MagicMock()
    tx_col = MagicMock()
    tx_col.update_one = AsyncMock()
    wallet_col = MagicMock()
    wallet_col.update_one = AsyncMock()
    collections = {"wallet_transactions": tx_col, "wallet": wallet_col}
    mock_mongo.__getitem__.side_effect = collections.__getitem__

    mgr = InverseSyncManager(mongo_db=mock_mongo)
    mgr.enabled = True
    ok = await mgr.sync_wallet_transaction_to_mongo("tx1", "u1", 5000, "CREDIT", 15000)
    assert ok is True
    wallet_col.update_one.assert_awaited_once()

    # Unsupported outbox event must return False (never silently PROCESSED)
    worker = MongoOutboxWorker()
    assert await worker.dispatch_event_to_postgres({"event_type": "unknown.event", "aggregate_id": "agg1", "payload": {}}, MagicMock()) is False

    # Stale PROCESSING event (> 5 min) must be fetched and re-claimable
    stale_time = datetime.now(timezone.utc) - timedelta(minutes=10)
    outbox_col = [
        {"event_id": "evt_stale", "status": "PROCESSING", "claimed_at": stale_time}
    ]
    om = MongoOutboxManager()
    with patch.object(om, "_get_collection", return_value=outbox_col):
        pending = await om.fetch_pending_events(batch_size=10)
        assert len(pending) == 1
        assert await om.claim_event("evt_stale") is True
