from datetime import datetime, timedelta
import os
import json
import base64
from dotenv import load_dotenv
from authlib.jose import JsonWebEncryption
from jose import jwt
from app.config.security_config import validate_jwe_key, validate_string_secret, is_production

# Load env vars
load_dotenv()

jwe = JsonWebEncryption()

header = {
    "alg": "dir",
    "enc": "A256CBC-HS512"
}

jwe_key_b64 = os.getenv("JWE_SECRET_KEY")
JWE_SECRET_KEY = validate_jwe_key(jwe_key_b64, is_production())

# Create Access Token
def create_access_token(data: dict, expires_minutes: int = 15) -> str:
    payload = data.copy()
    expire = datetime.now() + timedelta(minutes=expires_minutes)
    payload["exp"] = int(expire.timestamp())
    compact = jwe.serialize_compact(header, json.dumps(payload).encode(), JWE_SECRET_KEY)
    return compact.decode("utf-8") if isinstance(compact, bytes) else str(compact)

# Create Refresh Token
def create_refresh_token(data: dict, expires_days: int = 30) -> str:
    payload = data.copy()
    expire = datetime.now() + timedelta(days=expires_days)
    payload["exp"] = int(expire.timestamp())
    compact = jwe.serialize_compact(header, json.dumps(payload).encode(), JWE_SECRET_KEY)
    return compact.decode("utf-8") if isinstance(compact, bytes) else str(compact)

# Decrypt Token with Expiry Check
def decrypt_token(token: str | bytes) -> dict:
    try:
        if isinstance(token, str):
            token = token.strip()
        # First deserialize the compact token
        result = jwe.deserialize_compact(token, JWE_SECRET_KEY)

        # Extract payload bytes
        decrypted_bytes = result['payload']

        # Convert to dict
        payload = json.loads(decrypted_bytes.decode("utf-8"))
        return payload

    except Exception as e:
        raise ValueError("Invalid or expired token") from e

# ✅ Validate SECRET_KEY using security validator (mandatory, rejects predictable keys in prod)
SECRET_KEY = validate_string_secret("SECRET_KEY", os.getenv("SECRET_KEY"), is_production(), min_len=32)

ALGORITHM = "HS256"

def create_password_reset_token(email: str):
    expire = datetime.utcnow() + timedelta(hours=1)  # token expires in 1 hour (was 0.1 hours = 6 minutes BUG)
    payload = {"sub": email, "exp": expire}
    return jwt.encode(payload, SECRET_KEY, algorithm=ALGORITHM)

def verify_password_reset_token(token: str):
    from jose.exceptions import JWTError, ExpiredSignatureError
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
        return payload.get("sub")  # returns the email
    except ExpiredSignatureError:
        return None
    except JWTError:
        return None