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
import json
import secrets
import struct
import base64
from datetime import datetime, timezone
from typing import Optional

from cryptography.hazmat.primitives import padding as sym_padding
from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes


def generate_zego_token(
    user_id: str,
    effective_time: int = 3600,
    room_id: Optional[str] = None,
) -> str:
    """
    Generate an official ZEGOCLOUD Token04 ("04" + base64) authentication token.

    Matches ZEGOCLOUD `zego_server_assistant` Token04 binary layout:
      expire(8B !q) + iv_len(2B !h) + iv(16B) + cipher_len(2B !h) + AES-CBC(PKCS7(json))
    """
    app_id_raw = os.getenv("ZEGO_APP_ID")
    server_secret = os.getenv("ZEGO_SERVER_SECRET")

    if not app_id_raw or not server_secret:
        raise RuntimeError(
            "ZEGO_APP_ID or ZEGO_SERVER_SECRET not configured. "
            "Add them to your .env file to enable video/audio calls."
        )

    try:
        app_id = int(app_id_raw)
    except ValueError as exc:
        raise RuntimeError("ZEGO_APP_ID must be a valid integer") from exc

    if app_id <= 0:
        raise RuntimeError("ZEGO_APP_ID must be a positive integer")
    if not isinstance(user_id, str) or not user_id.strip():
        raise ValueError("user_id must be a non-empty string")
    if len(server_secret.encode("utf-8")) != 32:
        raise RuntimeError("ZEGO_SERVER_SECRET must be a 32-byte string for Token04")
    if not isinstance(effective_time, int) or effective_time <= 0:
        raise ValueError("effective_time must be a positive integer")

    create_time = int(datetime.now(timezone.utc).timestamp())
    expire_time = create_time + effective_time
    nonce = secrets.randbits(31)

    payload_str = ""
    if room_id:
        payload_str = json.dumps(
            {
                "room_id": room_id,
                "privilege": {1: 1, 2: 1},
                "stream_id_list": None,
            },
            separators=(",", ":"),
        )

    token_body = {
        "app_id": app_id,
        "user_id": user_id,
        "nonce": nonce,
        "ctime": create_time,
        "expire": expire_time,
        "payload": payload_str,
    }
    plain_bytes = json.dumps(token_body, separators=(",", ":"), ensure_ascii=False).encode("utf-8")

    iv_chars = "0123456789abcdefghijklmnopqrstuvwxyz"
    iv_str = "".join(secrets.choice(iv_chars) for _ in range(16))
    iv_bytes = iv_str.encode("utf-8")

    padder = sym_padding.PKCS7(128).padder()
    padded = padder.update(plain_bytes) + padder.finalize()

    cipher = Cipher(algorithms.AES(server_secret.encode("utf-8")), modes.CBC(iv_bytes))
    encryptor = cipher.encryptor()
    encrypt_buf = encryptor.update(padded) + encryptor.finalize()

    packed = (
        struct.pack("!q", expire_time)
        + struct.pack("!h", len(iv_bytes))
        + iv_bytes
        + struct.pack("!h", len(encrypt_buf))
        + encrypt_buf
    )
    return "04" + base64.b64encode(packed).decode("utf-8")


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
