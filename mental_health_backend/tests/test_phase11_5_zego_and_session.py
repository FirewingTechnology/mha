import base64
import json
import struct
from datetime import datetime, timedelta, timezone
from unittest.mock import AsyncMock, MagicMock, patch

import pytest
from bson import ObjectId
from cryptography.hazmat.primitives import padding as sym_padding
from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes
from fastapi.testclient import TestClient

from app.main import app
from app.utils.auth_guard import require_roles
from app.utils.zego_utils import generate_zego_token


@pytest.fixture(autouse=True)
def reset_overrides():
    yield
    app.dependency_overrides.clear()


def _override_user(user_id: str, role: str):
    async def _dep():
        return {"userId": user_id, "role": role, "db_user": {}}

    for route in app.routes:
        pass
    # Override all matching role_checker dependencies via dependency_overrides_provider or patch
    return _dep


def test_generate_zego_token04_structure_and_aes_decryption(monkeypatch):
    """Verify Token04 starts with '04', packs binary header, and AES-CBC decrypts to valid JSON."""
    test_secret = "0123456789abcdef0123456789abcdef"  # 32-byte test-only secret
    monkeypatch.setenv("ZEGO_APP_ID", "123456789")
    monkeypatch.setenv("ZEGO_SERVER_SECRET", test_secret)

    token = generate_zego_token("user_42", effective_time=1800, room_id="SES-ROOM01")
    assert token.startswith("04")

    raw = base64.b64decode(token[2:])
    expire_time = struct.unpack("!q", raw[0:8])[0]
    iv_len = struct.unpack("!h", raw[8:10])[0]
    assert iv_len == 16
    iv_bytes = raw[10:26]
    cipher_len = struct.unpack("!h", raw[26:28])[0]
    encrypt_buf = raw[28:]
    assert len(encrypt_buf) == cipher_len

    cipher = Cipher(algorithms.AES(test_secret.encode("utf-8")), modes.CBC(iv_bytes))
    decryptor = cipher.decryptor()
    padded = decryptor.update(encrypt_buf) + decryptor.finalize()
    unpadder = sym_padding.PKCS7(128).unpadder()
    plain = (unpadder.update(padded) + unpadder.finalize()).decode("utf-8")
    body = json.loads(plain)

    assert body["app_id"] == 123456789
    assert body["user_id"] == "user_42"
    assert body["expire"] == expire_time
    payload = json.loads(body["payload"])
    assert payload["room_id"] == "SES-ROOM01"
    assert payload["privilege"] == {"1": 1, "2": 1}


def test_generate_zego_token04_validation_errors(monkeypatch):
    monkeypatch.setenv("ZEGO_APP_ID", "123456")
    monkeypatch.setenv("ZEGO_SERVER_SECRET", "short_secret")
    with pytest.raises(RuntimeError, match="32-byte"):
        generate_zego_token("user_1")

    monkeypatch.setenv("ZEGO_SERVER_SECRET", "0123456789abcdef0123456789abcdef")
    with pytest.raises(ValueError, match="non-empty"):
        generate_zego_token("")


@pytest.mark.asyncio
async def test_accept_delivers_participant_scoped_tokens_only(monkeypatch):
    """Caller receives caller token via Socket.IO; callee receives callee token via REST & Socket.IO."""
    monkeypatch.setenv("ZEGO_APP_ID", "123456789")
    monkeypatch.setenv("ZEGO_SERVER_SECRET", "0123456789abcdef0123456789abcdef")

    from app.services.live_session_routes import accept_consultation_request

    now = datetime.now(timezone.utc)
    req_doc = {
        "requestId": "REQ-ZEGO01",
        "userId": "patient_1",
        "expertId": "expert_1",
        "userName": "Patient One",
        "expertName": "Dr. Expert",
        "mode": "video",
        "status": "PENDING",
        "ratePerMinute": 20.0,
        "expiresAt": now + timedelta(minutes=2),
    }

    fake_db = MagicMock()
    fake_db["consultation_requests"].find_one = AsyncMock(return_value=req_doc)
    fake_db["consultation_requests"].update_one = AsyncMock()
    fake_db["wallet_holds"].insert_one = AsyncMock()
    fake_db["live_sessions"].insert_one = AsyncMock()

    emitted = []

    def capture_emit(event, payload, room=None):
        emitted.append((event, room, payload))

    with patch("app.services.live_session_routes.db", fake_db), \
         patch("app.services.live_session_routes.get_wallet_balance", new=AsyncMock(return_value=200.0)), \
         patch("app.services.live_session_routes.get_user_id_aliases", new=AsyncMock(side_effect=lambda x: [x])), \
         patch("app.services.live_session_routes.safe_emit", side_effect=capture_emit), \
         patch("app.services.live_session_routes.redis_manager.get_client", new=AsyncMock(return_value=None)):
        res = await accept_consultation_request(
            {"requestId": "REQ-ZEGO01"},
            current_user={"userId": "expert_1", "role": "psychiatrist", "db_user": {}},
        )

    assert res["success"] is True
    assert res["zegoToken"].startswith("04")
    callee_token = res["zegoToken"]

    caller_payloads = [p for ev, room, p in emitted if ev == "session.accepted" and room == "user:patient_1"]
    callee_payloads = [p for ev, room, p in emitted if ev == "session.accepted" and room == "user:expert_1"]
    assert caller_payloads and callee_payloads
    caller_token = caller_payloads[0]["zegoToken"]
    assert caller_token.startswith("04")
    assert caller_token != callee_token
    assert callee_payloads[0]["zegoToken"] == callee_token
    assert "zegoCallerToken" not in callee_payloads[0]
    assert "zegoCalleeToken" not in caller_payloads[0]


@pytest.mark.asyncio
async def test_accept_handles_missing_zego_config_safely(monkeypatch):
    monkeypatch.delenv("ZEGO_APP_ID", raising=False)
    monkeypatch.delenv("ZEGO_SERVER_SECRET", raising=False)

    from app.services.live_session_routes import accept_consultation_request

    req_doc = {
        "requestId": "REQ-NOZEGO",
        "userId": "patient_1",
        "expertId": "expert_1",
        "mode": "audio",
        "status": "PENDING",
        "ratePerMinute": 10.0,
    }
    fake_db = MagicMock()
    fake_db["consultation_requests"].find_one = AsyncMock(return_value=req_doc)
    fake_db["consultation_requests"].update_one = AsyncMock()
    fake_db["wallet_holds"].insert_one = AsyncMock()
    fake_db["live_sessions"].insert_one = AsyncMock()

    with patch("app.services.live_session_routes.db", fake_db), \
         patch("app.services.live_session_routes.get_wallet_balance", new=AsyncMock(return_value=100.0)), \
         patch("app.services.live_session_routes.get_user_id_aliases", new=AsyncMock(side_effect=lambda x: [x])), \
         patch("app.services.live_session_routes.safe_emit"), \
         patch("app.services.live_session_routes.redis_manager.get_client", new=AsyncMock(return_value=None)):
        res = await accept_consultation_request(
            {"requestId": "REQ-NOZEGO"},
            current_user={"userId": "expert_1", "role": "counselor", "db_user": {}},
        )
    assert res["success"] is True
    assert res["zegoToken"] is None


@pytest.mark.asyncio
async def test_request_status_scopes_tokens_and_blocks_unauthorized():
    from fastapi import HTTPException
    from app.services.live_session_routes import get_consultation_request_status

    req_doc = {"requestId": "REQ-STAT01", "userId": "patient_1", "expertId": "expert_1", "status": "ACCEPTED"}
    sess_doc = {
        "_id": ObjectId(),
        "sessionId": "SES-STAT01",
        "requestId": "REQ-STAT01",
        "zegoCallerToken": "04caller",
        "zegoCalleeToken": "04callee",
    }

    colls = {
        "consultation_requests": MagicMock(),
        "live_sessions": MagicMock(),
    }
    colls["consultation_requests"].find_one = AsyncMock(return_value=req_doc)
    colls["live_sessions"].find_one = AsyncMock(return_value=dict(sess_doc))
    fake_db = MagicMock()
    fake_db.__getitem__.side_effect = colls.__getitem__

    with patch("app.services.live_session_routes.db", fake_db):
        r_caller = await get_consultation_request_status("REQ-STAT01", current_user={"userId": "patient_1", "role": "user"})
        assert r_caller["session"]["zegoToken"] == "04caller"
        assert "zegoCalleeToken" not in r_caller["session"]

        colls["live_sessions"].find_one = AsyncMock(return_value=dict(sess_doc))
        r_callee = await get_consultation_request_status("REQ-STAT01", current_user={"userId": "expert_1", "role": "psychiatrist"})
        assert r_callee["session"]["zegoToken"] == "04callee"
        assert "zegoCallerToken" not in r_callee["session"]

        with pytest.raises(HTTPException) as exc:
            await get_consultation_request_status("REQ-STAT01", current_user={"userId": "intruder_99", "role": "user"})
        assert exc.value.status_code == 403


@pytest.mark.asyncio
@pytest.mark.parametrize("status_val", ["CONNECTING", "ACTIVE", "RECONNECTING", "initiated", "active", "reconnecting"])
async def test_my_session_supports_all_statuses_and_preserves_session_id(status_val):
    from app.services.live_session_routes import get_my_active_session

    oid = ObjectId()
    sess_doc = {
        "_id": oid,
        "sessionId": "SES-CUSTOM99",
        "requestId": "REQ-CUSTOM99",
        "userId": "patient_1",
        "expertId": "expert_1",
        "status": status_val,
        "mode": "video",
        "sessionType": "video",
        "ratePerMinute": 25.0,
        "zegoCallerToken": "04caller_tok",
        "zegoCalleeToken": "04callee_tok",
    }
    fake_db = MagicMock()
    fake_db["live_sessions"].find_one = AsyncMock(return_value=sess_doc)

    with patch("app.services.live_session_routes.db", fake_db):
        res_caller = await get_my_active_session(current_user={"userId": "patient_1", "role": "user"})
        assert res_caller["sessionId"] == "SES-CUSTOM99"
        assert res_caller["status"] == status_val
        assert res_caller["zegoToken"] == "04caller_tok"

        res_callee = await get_my_active_session(current_user={"userId": "expert_1", "role": "counselor"})
        assert res_callee["zegoToken"] == "04callee_tok"

        # Fallback to ObjectId string if sessionId absent
        del sess_doc["sessionId"]
        res_oid = await get_my_active_session(current_user={"userId": "patient_1", "role": "user"})
        assert res_oid["sessionId"] == str(oid)
