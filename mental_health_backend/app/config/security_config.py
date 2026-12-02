"""
app/config/security_config.py — Cryptographic Secrets & Configuration Validation
================================================================================
Enforces strict cryptographic validation and prevents predictable default secrets
from running in production environments.
"""

import os
import base64
import logging
from cryptography.fernet import Fernet

logger = logging.getLogger("mha-backend")

# Known insecure/demo values that MUST be rejected in production
KNOWN_INSECURE_SECRETS = {
    "JWE_SECRET_KEY": [
        "MDEyMzQ1Njc4OTAxMjM0NTY3ODkwMTIzNDU2Nzg5MDEyMzQ1Njc4OTAxMjM0NTY3ODkwMTIzNDU2Nzg5MDEyMw==",
        "your-jwe-secret-key-here",
        "generate_with_openssl_rand_base64_64",
    ],
    "FERNET_SECRET": [
        "MDEyMzQ1Njc4OTAxMjM0NTY3ODkwMTIzNDU2Nzg5MDE=",
        "your-fernet-secret-key-here",
        "generate_with_fernet_generate_key",
    ],
    "SECRET_KEY": [
        "nivara-jwt-production-auth-secret-key-2026",
        "test_secret_key",
        "secret",
        "your-secret-key-here",
        "generate_with_openssl_rand_hex_32",
    ],
    "SESSION_SECRET": [
        "nivara-session-secret-key-2026-production-hardened",
        "test_session_secret",
        "your-session-secret-key-here",
        "generate_with_openssl_rand_hex_32",
    ],
}

def is_production() -> bool:
    """Check if the environment is configured as production."""
    env = os.getenv("ENVIRONMENT", "").strip().lower()
    return env in ("production", "prod") or os.getenv("PROD", "").strip().lower() in ("true", "1")

def validate_jwe_key(raw_val: str, is_prod: bool) -> bytes:
    """
    Validate that the JWE secret key is non-predictable and decodes to exactly 64 raw bytes (512 bits)
    as required by Authlib JWE A256CBC-HS512 encryption.
    
    Primary canonical format: 64 raw bytes encoded in base64 (generate via `openssl rand -base64 64`).
    Also supports 128-character hexadecimal representation (64 raw bytes).
    """
    if not raw_val:
        raise RuntimeError("CRITICAL: JWE_SECRET_KEY is mandatory and missing from environment.")

    stripped = raw_val.strip()

    # Check for known demo defaults
    if is_prod:
        for insecure in KNOWN_INSECURE_SECRETS["JWE_SECRET_KEY"]:
            if stripped == insecure:
                raise RuntimeError(
                    "CRITICAL SECURITY CONFIGURATION ERROR: JWE_SECRET_KEY is set to a known predictable "
                    "demo default. You MUST generate a unique, cryptographically random 64-byte key for production "
                    "(e.g. using `openssl rand -base64 64`)."
                )

    # Check for 64-character hex mistake (only 32 bytes, whereas A256CBC-HS512 requires 64 bytes)
    if len(stripped) == 64 and all(c in "0123456789abcdefABCDEF" for c in stripped):
        raise RuntimeError(
            "CRITICAL: JWE_SECRET_KEY is 64 hex characters (32 bytes), but A256CBC-HS512 requires "
            "exactly 64 raw bytes (512 bits). Generate a valid 64-byte base64 key using `openssl rand -base64 64`."
        )

    decoded = None
    # Support 128-character hexadecimal representation (64 bytes)
    if len(stripped) == 128 and all(c in "0123456789abcdefABCDEF" for c in stripped):
        try:
            decoded = bytes.fromhex(stripped)
        except ValueError:
            pass

    # Primary: Base64 decode (standard or urlsafe)
    if decoded is None:
        try:
            padding = len(stripped) % 4
            padded = stripped + ("=" * (4 - padding)) if padding else stripped
            decoded = base64.urlsafe_b64decode(padded)
        except Exception as e:
            raise RuntimeError(
                f"CRITICAL: Failed to decode JWE_SECRET_KEY: {str(e)}. "
                "Key must be a 64-byte base64 string (generate with `openssl rand -base64 64`)."
            )

    if len(decoded) != 64:
        raise RuntimeError(
            f"CRITICAL: JWE_SECRET_KEY must decode to exactly 64 raw bytes (got {len(decoded)} bytes). "
            "Generate using `openssl rand -base64 64`."
        )

    # In production, check for repetitive trivial patterns
    if is_prod and b"01234567890123456789" in decoded:
        raise RuntimeError(
            "CRITICAL SECURITY CONFIGURATION ERROR: JWE_SECRET_KEY contains a predictable repetitive byte sequence. "
            "Generate a random key via `openssl rand -base64 64`."
        )

    return decoded

def validate_fernet_key(raw_val: str, is_prod: bool) -> bytes:
    """Validate that FERNET_SECRET initializes a valid Fernet cipher and is not a known default."""
    if not raw_val:
        raise RuntimeError("CRITICAL: FERNET_SECRET is mandatory and missing from environment.")

    if is_prod:
        for insecure in KNOWN_INSECURE_SECRETS["FERNET_SECRET"]:
            if raw_val.strip() == insecure:
                raise RuntimeError(
                    "CRITICAL SECURITY CONFIGURATION ERROR: FERNET_SECRET is set to a known predictable demo default. "
                    "Generate a unique 32-byte Fernet key for production (e.g. `python -c 'from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())'`)."
                )

    try:
        key_bytes = raw_val.encode() if isinstance(raw_val, str) else raw_val
        Fernet(key_bytes)
    except Exception as e:
        raise RuntimeError(f"CRITICAL: FERNET_SECRET is not a valid 32-byte Fernet key: {str(e)}")

    return key_bytes

def validate_string_secret(name: str, raw_val: str, is_prod: bool, min_len: int = 32) -> str:
    """Validate high-entropy string secret (JWT SECRET_KEY, SESSION_SECRET)."""
    if not raw_val:
        raise RuntimeError(f"CRITICAL: {name} is mandatory and missing from environment.")

    if is_prod:
        insecure_list = KNOWN_INSECURE_SECRETS.get(name, [])
        for insecure in insecure_list:
            if raw_val.strip() == insecure:
                raise RuntimeError(
                    f"CRITICAL SECURITY CONFIGURATION ERROR: {name} is set to a known demo default. "
                    f"Generate a random high-entropy key for production (e.g. `openssl rand -hex 32`)."
                )

        if len(raw_val.strip()) < min_len:
            raise RuntimeError(
                f"CRITICAL: {name} must be at least {min_len} characters long for production security."
            )

    return raw_val.strip()

def validate_security_configuration():
    """
    Validates complete application cryptographic configuration on startup.
    Fails startup immediately in production if predictable secrets or missing keys exist.
    """
    is_prod = is_production()

    jwe_raw = os.getenv("JWE_SECRET_KEY")
    fernet_raw = os.getenv("FERNET_SECRET")
    secret_key = os.getenv("SECRET_KEY")
    session_secret = os.getenv("SESSION_SECRET")

    # Validate each key
    validate_jwe_key(jwe_raw, is_prod)
    validate_fernet_key(fernet_raw, is_prod)
    validate_string_secret("SECRET_KEY", secret_key, is_prod, min_len=32)
    validate_string_secret("SESSION_SECRET", session_secret, is_prod, min_len=32)

    if not is_prod:
        # Check if predictable defaults are in use in dev and log clear warnings
        if (jwe_raw in KNOWN_INSECURE_SECRETS["JWE_SECRET_KEY"] or
            fernet_raw in KNOWN_INSECURE_SECRETS["FERNET_SECRET"] or
            secret_key in KNOWN_INSECURE_SECRETS["SECRET_KEY"] or
            session_secret in KNOWN_INSECURE_SECRETS["SESSION_SECRET"]):
            logger.warning(
                "⚠️  SECURITY NOTICE: Development environment is using sample/default cryptographic keys. "
                "These keys will be strictly rejected when ENVIRONMENT=production."
            )
        else:
            logger.info("✅ Cryptographic secrets validated successfully (Development mode).")
    else:
        logger.info("🔒 Cryptographic secrets validated: Production entropy requirements satisfied.")
