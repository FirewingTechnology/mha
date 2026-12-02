"""
zego_utils.py — NIVARA ZEGOCLOUD Utilities (Single Owner)
===========================================================
All ZEGOCLOUD token generation and URL helpers live here.

Previously duplicated in 4 files:
  - call_meet_routes.py
  - googlemeet_routes.py
  - zego_socket.py
  - socket_utils.py

Every file should now import from here instead.
"""

import os
import hmac
import hashlib
import base64
import json
import uuid
from datetime import datetime, timedelta
from typing import Optional


def generate_zego_token(user_id: str, effective_time: int = 3600) -> str:
    """
    Generate a ZEGOCLOUD authentication token for a given user.

    Args:
        user_id:        The user's unique ID (string)
        effective_time: Token validity in seconds (default: 1 hour)

    Returns:
        Base64-encoded token string for ZEGOCLOUD SDK authentication.

    Raises:
        RuntimeError: If ZEGO_APP_ID or ZEGO_SERVER_SECRET env vars are missing.
    """
    app_id = os.getenv("ZEGO_APP_ID")
    server_secret = os.getenv("ZEGO_SERVER_SECRET")

    if not app_id or not server_secret:
        raise RuntimeError(
            "ZEGO_APP_ID or ZEGO_SERVER_SECRET not configured. "
            "Add them to your .env file to enable video/audio calls."
        )

    payload = {
        "app_id":  int(app_id),
        "user_id": user_id,
        "nonce":   uuid.uuid4().hex,
        "ctime":   int(datetime.utcnow().timestamp()),
        "expire":  int((datetime.utcnow() + timedelta(seconds=effective_time)).timestamp()),
    }
    payload_bytes = json.dumps(payload, separators=(",", ":")).encode()
    sign = hmac.new(server_secret.encode(), payload_bytes, hashlib.sha256).digest()
    token = base64.b64encode(payload_bytes + b"." + sign).decode()
    return token


def get_zego_join_url(room_id: str) -> Optional[str]:
    """
    Build a full join URL for a ZEGOCLOUD room.

    Returns None if ZEGO_JOIN_BASE_URL is not configured.
    """
    base = os.getenv("ZEGO_JOIN_BASE_URL")
    if not base:
        return None
    sep = "&" if "?" in base else "?"
    return f"{base}{sep}roomId={room_id}"
