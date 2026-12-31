from fastapi import APIRouter, HTTPException, Depends, Request, status
from fastapi.security import OAuth2PasswordBearer
from app.utils.jwt_tokens import create_access_token, decrypt_token
from app.database.mongo import db
from bson import ObjectId
from datetime import datetime
import traceback
from typing import List

router = APIRouter(prefix="/api", tags=["Auth"])
oauth2_scheme = OAuth2PasswordBearer(tokenUrl="/api/login")

# MongoDB collections mapping
ROLE_COLLECTIONS = {
    "psychiatrist": ("psychiatrists", "_id"),
    "psychiatrists": ("psychiatrists", "_id"),
    "doctor": ("psychiatrists", "_id"),
    "doctors": ("psychiatrists", "_id"),
    "counselor": ("counselors", "_id"),
    "counselors": ("counselors", "_id"),
    "therapist": ("counselors", "_id"),
    "mentor": ("mentors", "_id"),
    "mentors": ("mentors", "_id"),
    "buddy": ("buddies", "_id"),
    "buddies": ("buddies", "_id"),
    "business_coach": ("business_coaches", "_id"),
    "business_coaches": ("business_coaches", "_id"),
    "admin": ("admin", "_id"),
    "superadmin": ("admin", "_id"),
    "super_admin": ("admin", "_id"),
    "finance_manager": ("admin", "_id"),
    "clinical_lead": ("admin", "_id"),
    "support_agent": ("admin", "_id"),
    "operations_admin": ("admin", "_id"),
    "content_admin": ("admin", "_id"),
    "compliance_admin": ("admin", "_id"),
    "finance_admin": ("admin", "_id"),
    "security_admin": ("admin", "_id"),
    "user": ("patients", "_id"),
    "patient": ("patients", "_id"),
    "patients": ("patients", "_id"),
    "client": ("patients", "_id"),
}

def error_response(status_code: int, message: str, error: str, errors: list):
    """Standard error response"""
    raise HTTPException(
        status_code=status_code,
        detail={
            "success": False,
            "status": status_code,
            "message": message,
            "data": None,
            "error": error,
            "errors": errors or []
        }
    )

async def get_current_user(token: str = Depends(oauth2_scheme), request: Request = None):
    """
    Get current user from access token.
    Automatically refreshes token using refresh token if expired.
    """
    try:
        if not token:
            raise HTTPException(status_code=401, detail="Missing authentication token")

        payload = decrypt_token(token)
        if not payload:
            raise HTTPException(status_code=401, detail="Token decryption failed")

        exp = payload.get("exp")
        if not exp or datetime.utcnow().timestamp() > exp:
            # Access token expired, try refresh token
            refresh_token = request.headers.get("X-Refresh-Token") if request is not None else None
            if not refresh_token:
                raise HTTPException(status_code=401, detail="Token expired and no refresh token provided")

            # Validate refresh token in DB
            refresh_payload = decrypt_token(refresh_token)
            if not refresh_payload:
                raise HTTPException(status_code=401, detail="Invalid refresh token")
            refresh_exp = refresh_payload.get("exp")
            if not refresh_exp or datetime.utcnow().timestamp() > refresh_exp:
                raise HTTPException(status_code=401, detail="Refresh token expired")
            role = (refresh_payload.get("role") or "user").lower()
            userId = refresh_payload.get("userId")
            collection_name, id_field = ROLE_COLLECTIONS.get(role, ("patients", "_id"))
            collection = db[collection_name]

            query_or = [{"userId": userId}, {"patientId": userId}, {"doctorId": userId}, {"counselorId": userId}, {"psychiatristId": userId}, {"mentorId": userId}, {"buddyId": userId}]
            if ObjectId.is_valid(userId):
                query_or.append({"_id": ObjectId(userId)})
            else:
                query_or.append({"_id": userId})

            db_user = await collection.find_one({"$or": query_or})
            if not db_user or db_user.get("refreshToken") != refresh_token:
                raise HTTPException(status_code=403, detail="Refresh token invalid or revoked")

            # Issue new access token
            new_access_token = create_access_token(refresh_payload)
            request.state.new_access_token = new_access_token
            payload = refresh_payload

        # Fetch DB user normally
        role = (payload.get("role") or "user").lower()
        userId = payload.get("userId")
        collection_name, id_field = ROLE_COLLECTIONS.get(role, ("patients", "_id"))
        collection = db[collection_name]

        query_or = [{"userId": userId}, {"patientId": userId}, {"doctorId": userId}, {"counselorId": userId}, {"psychiatristId": userId}, {"mentorId": userId}, {"buddyId": userId}]
        if ObjectId.is_valid(userId):
            query_or.append({"_id": ObjectId(userId)})
        else:
            query_or.append({"_id": userId})

        db_user = await collection.find_one({"$or": query_or})
        if not db_user:
            # Fallback across users collection
            db_user = await db["users"].find_one({"$or": query_or})

        if not db_user:
            raise HTTPException(status_code=404, detail=f"{role.capitalize()} with ID '{userId}' not found")

        # 🔹 Authentication Hardening: Enforce active session (reject revoked/logged-out tokens)
        from app.database.mongo import sessions_collection
        active_session = await sessions_collection.find_one({"userId": userId, "isActive": True})
        if not active_session:
            active_session = await sessions_collection.find_one({"userId": str(db_user.get("_id")), "isActive": True})
        if not active_session:
            raise HTTPException(status_code=401, detail="Session has been revoked or expired")

        # 🔹 Tenant Isolation: Derive tenant from trusted user context; reject spoofed X-Tenant-ID
        from app.utils.tenant_middleware import current_tenant_id
        trusted_tenant = db_user.get("tenantId") or payload.get("tenantId")
        header_tenant = request.headers.get("X-Tenant-ID") if request else None
        if header_tenant and role != "admin":
            if not trusted_tenant or header_tenant != trusted_tenant:
                raise HTTPException(status_code=403, detail="Cross-tenant access denied")
        if trusted_tenant:
            current_tenant_id.set(trusted_tenant)

        payload["db_user"] = db_user
        return payload

    except HTTPException:
        raise
    except Exception as e:
        traceback.print_exc()
        raise HTTPException(status_code=401, detail=f"Token validation failed: {str(e)}")

# Role-based auth dependency with synonym normalization
def require_roles(allowed_roles: List[str]):
    norm_allowed = set()
    for r in allowed_roles:
        r_low = r.lower()
        norm_allowed.add(r_low)
        if r_low in ("user", "patient", "client"):
            norm_allowed.update(["user", "patient", "client", "patients"])
        if r_low in ("doctor", "psychiatrist", "psychiatrists"):
            norm_allowed.update(["doctor", "psychiatrist", "psychiatrists"])
        if r_low in ("counselor", "counselors", "therapist"):
            norm_allowed.update(["counselor", "counselors", "therapist"])

    async def role_checker(current_user: dict = Depends(get_current_user)):
        user_role = (current_user.get("role") or "user").lower()
        if user_role not in norm_allowed:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="You do not have permission to perform this action"
            )
        return current_user
    return role_checker

# Predefined role dependencies
get_psychiatrist_user = require_roles(["psychiatrist"])
get_counselor_user = require_roles(["counselor"])
get_admin_user = require_roles(["admin"])
get_patient_user = require_roles(["user", "patient"])

