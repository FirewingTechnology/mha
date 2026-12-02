from passlib.context import CryptContext
from cryptography.fernet import Fernet
import os
from dotenv import load_dotenv
from app.config.security_config import validate_fernet_key, is_production

# -------------------------------
# Load Fernet key with security validation
# -------------------------------
load_dotenv()
raw_fernet = os.getenv("FERNET_SECRET")
FERNET_SECRET = validate_fernet_key(raw_fernet, is_production())
fernet = Fernet(FERNET_SECRET)

def encrypt_token(token: str | bytes) -> str:
    if isinstance(token, str):
        token = token.encode()
    return fernet.encrypt(token).decode()

def decrypt_token(encrypted: str | bytes) -> str:
    if isinstance(encrypted, bytes):
        decrypted = fernet.decrypt(encrypted)
    elif isinstance(encrypted, str):
        decrypted = fernet.decrypt(encrypted.encode())
    else:
        raise ValueError("Invalid encrypted token type")
    return decrypted.decode()

# -------------------------------
# Password hashing utilities
# -------------------------------
pwd_context = CryptContext(schemes=["argon2", "bcrypt"], deprecated="auto")

def hash_password(password: str) -> str:
    """Hash a plain password"""
    return pwd_context.hash(password)

def verify_password(plain_password: str, hashed_password: str) -> bool:
    """Verify a plain password against a hashed password"""
    return pwd_context.verify(plain_password, hashed_password)
