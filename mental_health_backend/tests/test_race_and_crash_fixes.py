import asyncio
from datetime import datetime, timezone, timedelta
from unittest.mock import AsyncMock, MagicMock, patch
import pytest

from app.services import live_session_routes, ping_engine, appointment_request_routes, login_routes


def test_live_session_routes_has_timedelta():
    assert hasattr(live_session_routes, "timedelta")
    now = datetime.now(timezone.utc)
    assert (now + live_session_routes.timedelta(seconds=30)) > now


@pytest.mark.asyncio
async def test_terminate_session_concurrent_callers_only_credit_once():
    session_doc = {
        "_id": "507f1f77bcf86cd799439011",
        "sessionId": "sess-race-1",
        "status": "active",
        "ratePerMinute": 20.0,
        "billingStartedAt": datetime.now(timezone.utc) - timedelta(seconds=75),
        "userId": "user-1",
        "expertId": "expert-1",
        "expertRole": "counselor",
        "walletHoldId": "hold-1",
    }
    claimed_once = {"done": False}

    async def fake_find_one(query):
        return dict(session_doc)

    async def fake_find_one_and_update(filt, update, **kwargs):
        await asyncio.sleep(0.01)
        if not claimed_once["done"]:
            claimed_once["done"] = True
            return dict(session_doc)
        return None

    fake_live_sessions = MagicMock()
    fake_live_sessions.find_one = fake_find_one
    fake_live_sessions.find_one_and_update = fake_find_one_and_update
    fake_live_sessions.update_one = AsyncMock()

    fake_coll = MagicMock()
    fake_coll.update_one = AsyncMock()
    fake_coll.insert_one = AsyncMock()

    fake_db = {
        "live_sessions": fake_live_sessions,
        "counselors": fake_coll,
        "ai_summaries": fake_coll,
    }

    fake_sio = MagicMock()
    fake_sio.emit = AsyncMock()
    fake_presence = MagicMock()
    fake_presence.set_status = AsyncMock()

    with patch.object(ping_engine, "db", fake_db), \
         patch("app.services.chat_routes.sio", fake_sio), \
         patch("app.services.chat_routes.presence", fake_presence), \
         patch("app.services.wallet_service.commit_wallet_hold", new=AsyncMock()) as mock_commit, \
         patch("app.services.wallet_service.release_wallet_hold", new=AsyncMock()), \
         patch("app.services.wallet_service.update_wallet_balance", new=AsyncMock()) as mock_credit:
        await asyncio.gather(
            ping_engine.terminate_session("sess-race-1", "timeout"),
            ping_engine.terminate_session("sess-race-1", "stale_cleanup"),
            ping_engine.terminate_session("sess-race-1", "force_end"),
        )

    assert mock_commit.await_count == 1
    assert mock_credit.await_count == 1


@pytest.mark.asyncio
async def test_get_psychiatrist_availability_uses_psychiatrist_id():
    fake_avail_coll = MagicMock()
    fake_avail_coll.find_one = AsyncMock(return_value={
        "doctor_id": "doc-123",
        "availability": [{"day": "Wednesday", "slots": [{"start": "09:00", "end": "10:00"}]}],
    })
    with patch.object(appointment_request_routes, "psychiatrist_availability_collection", fake_avail_coll), \
         patch.object(appointment_request_routes, "_doctor_is_available", new=AsyncMock(return_value=(True, "", datetime(2026, 12, 30, 9, 30)))), \
         patch.object(appointment_request_routes, "_has_conflict", new=AsyncMock(return_value=False)):
        res = await appointment_request_routes.get_psychiatrist_availability("doc-123", "2026-12-30", 30)

    assert res["doctorId"] == "doc-123"
    assert len(res["slots"]) == 2


@pytest.mark.asyncio
async def test_decide_appointment_returns_409_when_already_claimed():
    fake_ap_coll = MagicMock()
    fake_ap_coll.find_one = AsyncMock(return_value={
        "_id": "ap-1",
        "appointmentId": "APT-1",
        "doctorId": "doc-1",
        "status": "PENDING",
    })
    fake_ap_coll.find_one_and_update = AsyncMock(return_value=None)

    body = appointment_request_routes.AppointmentDecision(
        action="REJECT",
        rejectNote="Busy at that slot",
    )
    with patch.object(appointment_request_routes, "appointment_request_collection", fake_ap_coll):
        resp = await appointment_request_routes.decide_appointment(
            "APT-1",
            body=body,
            current_user={"roleUserId": "doc-1", "userId": "u-1", "role": "psychiatrist"},
        )
    assert resp.status_code == 409
