"""
dependencies.py — Auth Dependency Re-Exports
=============================================
All active routes import `get_current_user` and `get_admin_user` from here.

Previously this file had its own weaker JWT-only implementation of
get_current_user that did NOT do a database lookup, meaning revoked tokens
could still pass.

FIXED: Both functions are now re-exported from auth_guard.py which:
  - Decrypts the JWE token
  - Checks token expiry
  - Validates the user still exists in the database
  - Supports refresh token flow via X-Refresh-Token header
  - Detects revoked tokens by comparing refreshToken field in DB

This file is kept as the import target for all routes to avoid touching
35+ route files. All security improvements are inherited automatically.
"""

# ─────────────────────────────────────────────────────────────
# Single canonical auth dependency — do not define a second one
# ─────────────────────────────────────────────────────────────
from app.utils.auth_guard import (
    get_current_user,          # JWT + DB-verified user lookup
    require_roles,             # Role-based access control
)
from app.utils.jwt_tokens import decrypt_token  # kept for non-route utilities

# Re-export get_admin_user as a convenience dependency
async def get_admin_user(current_user: dict = None):
    """
    Dependency: ensures the authenticated user has role == 'admin'.
    Use as: current_user: dict = Depends(get_admin_user)
    """
    from fastapi import Depends, HTTPException, status
    from fastapi.security import OAuth2PasswordBearer
    oauth2_scheme = OAuth2PasswordBearer(tokenUrl="/api/login")

    async def _check(token: str = Depends(oauth2_scheme)):
        user = await get_current_user(token)
        if user.get("role") != "admin":
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Only admin access is allowed",
            )
        return user
    return _check

# Convenience: re-export get_admin_user as a FastAPI Depends-compatible function
from fastapi import Depends, HTTPException, status
from fastapi.security import OAuth2PasswordBearer as _OAuth2PasswordBearer
_oauth2_scheme = _OAuth2PasswordBearer(tokenUrl="/api/login")

async def get_admin_user(token: str = Depends(_oauth2_scheme)):
    """Admin-only guard. Requires role == 'admin' in the JWT payload."""
    user = await get_current_user(token)
    if user.get("role") != "admin":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Only admin access is allowed",
        )
    return user
