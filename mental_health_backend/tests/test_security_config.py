import pytest
import os
import base64
import json
from authlib.jose import JsonWebEncryption
from app.config.security_config import (
    validate_jwe_key,
    validate_fernet_key,
    validate_string_secret,
    validate_security_configuration,
    KNOWN_INSECURE_SECRETS,
)
from cryptography.fernet import Fernet

def test_jwe_validation_rejects_missing():
    with pytest.raises(RuntimeError, match="JWE_SECRET_KEY is mandatory"):
        validate_jwe_key("", is_prod=False)

def test_jwe_validation_rejects_insecure_default_in_production():
    insecure = KNOWN_INSECURE_SECRETS["JWE_SECRET_KEY"][0]
    with pytest.raises(RuntimeError, match="predictable demo default"):
        validate_jwe_key(insecure, is_prod=True)

def test_jwe_validation_rejects_invalid_byte_length():
    short_key = base64.urlsafe_b64encode(b"short" * 4).decode()
    with pytest.raises(RuntimeError, match="must decode to exactly 64 raw bytes"):
        validate_jwe_key(short_key, is_prod=False)

def test_jwe_validation_rejects_64_char_hex():
    # 64 hex chars is only 32 bytes, whereas 64 raw bytes are required
    hex_32_bytes = "a" * 64
    with pytest.raises(RuntimeError, match=r"64 hex characters \(32 bytes\)"):
        validate_jwe_key(hex_32_bytes, is_prod=False)

def test_jwe_validation_accepts_valid_base64_random_key():
    random_bytes = os.urandom(64)
    valid_key = base64.urlsafe_b64encode(random_bytes).decode()
    decoded = validate_jwe_key(valid_key, is_prod=True)
    assert decoded == random_bytes

def test_jwe_validation_accepts_valid_128_char_hex_key():
    random_bytes = os.urandom(64)
    valid_hex = random_bytes.hex()
    assert len(valid_hex) == 128
    decoded = validate_jwe_key(valid_hex, is_prod=True)
    assert decoded == random_bytes

def test_jwe_encryption_decryption_compatibility():
    raw_key = validate_jwe_key(base64.b64encode(os.urandom(64)).decode(), is_prod=False)
    jwe = JsonWebEncryption()
    header = {"alg": "dir", "enc": "A256CBC-HS512"}
    payload = {"sub": "founder_test", "role": "admin"}
    token = jwe.serialize_compact(header, json.dumps(payload).encode(), raw_key)
    res = jwe.deserialize_compact(token, raw_key)
    assert json.loads(res["payload"].decode()) == payload

def test_fernet_validation_rejects_insecure_default_in_production():
    insecure = KNOWN_INSECURE_SECRETS["FERNET_SECRET"][0]
    with pytest.raises(RuntimeError, match="predictable demo default"):
        validate_fernet_key(insecure, is_prod=True)

def test_fernet_validation_accepts_valid_key():
    valid_key = Fernet.generate_key().decode()
    key_bytes = validate_fernet_key(valid_key, is_prod=True)
    assert key_bytes == valid_key.encode()

def test_string_secret_rejects_insecure_default_in_production():
    insecure = KNOWN_INSECURE_SECRETS["SECRET_KEY"][0]
    with pytest.raises(RuntimeError, match="known demo default"):
        validate_string_secret("SECRET_KEY", insecure, is_prod=True)

def test_string_secret_rejects_short_in_production():
    with pytest.raises(RuntimeError, match="at least 32 characters"):
        validate_string_secret("SECRET_KEY", "too-short", is_prod=True, min_len=32)

def test_string_secret_accepts_valid_random_key():
    good_key = os.urandom(32).hex()
    res = validate_string_secret("SECRET_KEY", good_key, is_prod=True, min_len=32)
    assert res == good_key
