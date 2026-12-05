import asyncio
from datetime import datetime, timedelta, timezone
from unittest.mock import AsyncMock, MagicMock, patch

import pytest
from bson import ObjectId
from fastapi.testclient import TestClient

from app.main import app
from app.utils.dependencies import get_current_user
from app.services.live_session_routes import finalize_consultation_session
from app.services.ping_engine import terminate_session
from app.services.zego_socket import handle_session_end
from app.services.chat_routes import connect as sio_connect


@pytest.fixture(autouse=True)
def reset_overrides():
    yield
    app.dependency_overrides.clear()


@pytest.mark.asyncio
async def test_upfront_hold_finalization_no_double_debit_and_release_on_zero():
    """Verify upfront hold uses commit_wallet_hold (never update_wallet_balance debit again) and releases on 0 cost."""
    oid = ObjectId()
    now = datetime.now(timezone.utc)
    session_doc = {
        "_id": oid,
        "sessionId": "SES-HOLDTEST01",
        "userId": "user_1",
        "expertId": "expert_1",
        "expertName": "Dr. Test",
        "mode": "chat",
        "status": "ACTIVE",
        "connectedAt": now - timedelta(seconds=65),
        "rateSnapshotPaise": 2000,
        "platformCommissionPercent": 15,
        "walletHoldId": "hold_upfront_1",
    }

    fake_db = MagicMock()
    fake_db["live_sessions"].find_one_and_update = AsyncMock(return_value=session_doc)
    fake_db["live_sessions"].update_one = AsyncMock()
    fake_db["wallet_holds"].find_one = AsyncMock(return_value={"holdId": "hold_upfront_1", "amount": 100.0, "debitedUpfront": True, "status": "active"})
    fake_db["expert_earnings"].insert_one = AsyncMock()

    with patch("app.services.live_session_routes.db", fake_db), \
         patch("app.services.live_session_routes.get_wallet_balance", new=AsyncMock(return_value=50.0)), \
         patch("app.services.wallet_service.commit_wallet_hold", new=AsyncMock()) as mock_commit, \
         patch("app.services.wallet_service.release_wallet_hold", new=AsyncMock()) as mock_release, \
         patch("app.services.wallet_service.update_wallet_balance", new=AsyncMock()) as mock_update:
        res = await finalize_consultation_session("SES-HOLDTEST01", reason="user_ended")
        assert res["success"] is True
        assert res["durationMinutes"] == 2
        assert res["totalAmount"] == 40.0
        mock_commit.assert_awaited_once()
        mock_release.assert_not_awaited()
        # Only expert earning credit should call update_wallet_balance; user must NOT be debited again
        assert mock_update.await_count == 1
        assert mock_update.await_args.args[0] == "expert_1"
        assert mock_update.await_args.args[1] == 34.0

        # Now test 0-duration / failed consultation releases upfront hold
        session_doc["connectedAt"] = None
        res_zero = await finalize_consultation_session("SES-HOLDTEST01", reason="cancelled")
        assert res_zero["totalAmount"] == 0.0
        mock_release.assert_awaited_once()


@pytest.mark.asyncio
async def test_duplicate_and_concurrent_finalization_is_idempotent():
    """Verify duplicate or concurrent finalize_consultation_session only settles once."""
    oid = ObjectId()
    now = datetime.now(timezone.utc)
    session_doc = {
        "_id": oid,
        "sessionId": "SES-CONC01",
        "userId": "user_2",
        "expertId": "expert_2",
        "mode": "chat",
        "status": "ACTIVE",
        "connectedAt": now - timedelta(seconds=30),
        "rateSnapshotPaise": 1500,
        "platformCommissionPercent": 15,
    }
    completed_doc = {
        **session_doc,
        "status": "COMPLETED",
        "durationMinutes": 1,
        "totalAmount": 15.0,
        "professionalAmount": 12.75,
        "platformCommission": 2.25,
        "transactionId": "TX-CONS-DONE",
    }

    call_count = 0

    async def atomic_claim(*args, **kwargs):
        nonlocal call_count
        call_count += 1
        return session_doc if call_count == 1 else None

    fake_db = MagicMock()
    fake_db["live_sessions"].find_one_and_update = AsyncMock(side_effect=atomic_claim)
    fake_db["live_sessions"].find_one = AsyncMock(return_value=completed_doc)
    fake_db["live_sessions"].update_one = AsyncMock()
    fake_db["expert_earnings"].insert_one = AsyncMock()

    with patch("app.services.live_session_routes.db", fake_db), \
         patch("app.services.live_session_routes.get_wallet_balance", new=AsyncMock(return_value=100.0)), \
         patch("app.services.wallet_service.update_wallet_balance", new=AsyncMock()) as mock_update:
        r1, r2 = await asyncio.gather(
            finalize_consultation_session("SES-CONC01", reason="user_ended"),
            finalize_consultation_session("SES-CONC01", reason="user_ended"),
        )
        assert r1["success"] is True and r2["success"] is True
        # Only 1st caller executes user debit + expert credit (2 calls total, not 4)
        assert mock_update.await_count == 2


def test_cancel_consultation_request_endpoint():
    """Verify POST /api/live_sessions/cancel cancels pending REQ-... and returns 404 when missing."""
    app.dependency_overrides[get_current_user] = lambda: {"userId": "patient_1", "role": "user"}
    fake_db = MagicMock()
    fake_db["consultation_requests"].find_one_and_update = AsyncMock(
        return_value={"requestId": "REQ-ABC123", "userId": "patient_1", "expertId": "exp_1"}
    )
    client = TestClient(app)

    with patch("app.services.live_session_routes.db", fake_db):
        resp = client.post("/api/live_sessions/cancel", json={"requestId": "REQ-ABC123"})
        assert resp.status_code == 200
        assert resp.json()["status"] == "CANCELLED"

        fake_db["consultation_requests"].find_one_and_update = AsyncMock(return_value=None)
        resp_missing = client.post("/api/live_sessions/cancel", json={"requestId": "REQ-MISSING"})
        assert resp_missing.status_code == 404


@pytest.mark.asyncio
async def test_non_objectid_session_ids_do_not_crash_socket_or_ping_engine():
    """Verify SES-... / REQ-... IDs do not raise bson.errors.InvalidId in zego_socket or ping_engine."""
    fake_db = MagicMock()
    fake_db["live_sessions"].find_one = AsyncMock(return_value=None)

    with patch("app.services.zego_socket.db", fake_db), \
         patch("app.services.zego_socket.sio.get_session", new=AsyncMock(return_value={"userId": "user_1"})), \
         patch("app.services.zego_socket.sio.emit", new=AsyncMock()) as mock_emit:
        await handle_session_end("sid_1", {"sessionId": "SES-NONOBJECTID"})
        # Must not emit session.error with InvalidId
        for call in mock_emit.await_args_list:
            assert call.args[0] != "session.error"

    with patch("app.services.ping_engine.db", fake_db):
        # Should return cleanly without raising InvalidId
        await terminate_session("REQ-NONOBJECTID", "cancelled")


@pytest.mark.asyncio
async def test_socketio_connect_rejects_unauthenticated_client():
    """Verify Socket.IO connect returns False when no valid userId/token is supplied."""
    res = await sio_connect("sid_unauth", {"QUERY_STRING": "", "HTTP_AUTHORIZATION": ""}, auth={})
    assert res is False
