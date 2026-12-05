from datetime import datetime, timedelta, timezone
from unittest.mock import AsyncMock, MagicMock, patch

import pytest
from bson import ObjectId
from fastapi import HTTPException
from fastapi.testclient import TestClient

from app.main import app
from app.services.ping_engine import terminate_session
from app.utils.approval_middleware import check_professional_approval
from app.utils.auth_guard import get_current_user as auth_guard_get_current_user
from app.utils.dependencies import get_current_user


@pytest.fixture(autouse=True)
def clear_overrides():
    yield
    app.dependency_overrides.clear()


@pytest.mark.asyncio
async def test_ping_engine_uses_85_15_integer_paise_split():
    oid = ObjectId()
    session_doc = {
        "_id": oid,
        "userId": "user_1",
        "expertId": "expert_1",
        "status": "active",
        "startTime": datetime.now(timezone.utc) - timedelta(seconds=65),
        "ratePerMinute": 100.0,
    }
    mock_live = MagicMock()
    mock_live.find_one = AsyncMock(return_value=session_doc)
    mock_live.find_one_and_update = AsyncMock(return_value=session_doc)
    mock_live.update_one = AsyncMock()
    mock_sio = MagicMock()
    mock_sio.emit = AsyncMock()
    mock_presence = MagicMock()
    mock_presence.set_status = AsyncMock()

    with patch("app.services.ping_engine.db", {"live_sessions": mock_live, "counselors": mock_live}), \
         patch("app.services.ping_engine.redis_manager.get_client", AsyncMock(return_value=None)), \
         patch("app.services.chat_routes.sio", mock_sio), \
         patch("app.services.chat_routes.presence", mock_presence), \
         patch("app.services.ai_consultation_routes.generate_post_session_summary_task", new_callable=AsyncMock), \
         patch("app.services.wallet_service.update_wallet_balance", new_callable=AsyncMock) as mock_credit:
        await terminate_session(str(oid), "COMPLETED")
        mock_credit.assert_awaited_once()
        # 85% of 100.0 = 85.0 (NOT legacy 80.0)
        assert mock_credit.call_args[0][0] == "expert_1"
        assert mock_credit.call_args[0][1] == 85.0


@pytest.mark.asyncio
async def test_approval_middleware_denies_unapproved_and_missing_flag():
    # Unapproved professional (missing isApproved) -> 403
    with patch("app.utils.approval_middleware.db") as mock_db:
        mock_db.__getitem__.return_value.find_one = AsyncMock(return_value={"userId": "doc_1", "isActive": True})
        with pytest.raises(HTTPException) as exc:
            await check_professional_approval({"userId": "doc_1", "role": "psychiatrist"})
        assert exc.value.status_code == 403

        # Explicitly False -> 403
        mock_db.__getitem__.return_value.find_one = AsyncMock(return_value={"userId": "doc_1", "isApproved": False, "isActive": True})
        with pytest.raises(HTTPException) as exc2:
            await check_professional_approval({"userId": "doc_1", "role": "counselor"})
        assert exc2.value.status_code == 403

        # Inactive -> 403
        mock_db.__getitem__.return_value.find_one = AsyncMock(return_value={"userId": "doc_1", "isApproved": True, "isActive": False})
        with pytest.raises(HTTPException) as exc3:
            await check_professional_approval({"userId": "doc_1", "role": "psychiatrist"})
        assert exc3.value.status_code == 403

        # Approved & active -> allowed
        mock_db.__getitem__.return_value.find_one = AsyncMock(return_value={"userId": "doc_1", "isApproved": True, "isActive": True})
        res = await check_professional_approval({"userId": "doc_1", "role": "psychiatrist"})
        assert res["userId"] == "doc_1"

    # Patient & admin pass through
    assert (await check_professional_approval({"userId": "pat_1", "role": "user"}))["userId"] == "pat_1"
    assert (await check_professional_approval({"userId": "adm_1", "role": "admin"}))["userId"] == "adm_1"


def test_availability_and_zego_meet_block_unapproved_professionals():
    client = TestClient(app)

    async def deny_unapproved():
        raise HTTPException(status_code=403, detail="Account pending admin approval.")

    app.dependency_overrides[check_professional_approval] = deny_unapproved
    app.dependency_overrides[auth_guard_get_current_user] = lambda: {"userId": "doc_1", "role": "psychiatrist"}
    app.dependency_overrides[get_current_user] = lambda: {"userId": "doc_1", "role": "psychiatrist"}

    r1 = client.post("/api/psychiatrist_availability/", json={"doctor_id": "doc_1", "slots": []})
    assert r1.status_code == 403
    r2 = client.post("/api/appointments/appt_1/zego-meet")
    assert r2.status_code == 403
