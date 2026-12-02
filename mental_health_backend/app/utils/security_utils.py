import re
from passlib.context import CryptContext

# OTP/Token hashing (uses bcrypt but faster rounds since we expect fast validation)
token_context = CryptContext(schemes=["bcrypt"], deprecated="auto", bcrypt__rounds=10)

def hash_token(token: str) -> str:
    """Hashes a short-lived token or OTP"""
    return token_context.hash(token)

def verify_token(plain_token: str, hashed_token: str) -> bool:
    """Verifies a short-lived token or OTP"""
    return token_context.verify(plain_token, hashed_token)

def is_password_strong(password: str) -> tuple[bool, str]:
    """
    Validates if a password meets the strong password policy:
    - At least 8 characters
    - At least one uppercase letter
    - At least one lowercase letter
    - At least one number
    - At least one special character
    """
    if len(password) < 8:
        return False, "Password must be at least 8 characters long."
    if not re.search(r"[A-Z]", password):
        return False, "Password must contain at least one uppercase letter."
    if not re.search(r"[a-z]", password):
        return False, "Password must contain at least one lowercase letter."
    if not re.search(r"\d", password):
        return False, "Password must contain at least one number."
    if not re.search(r"[!@#$%^&*(),.?\":{}|<>]", password):
        return False, "Password must contain at least one special character (!@#$ etc.)."
        
    return True, "Password is strong."
