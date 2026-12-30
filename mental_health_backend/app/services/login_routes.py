from bson import ObjectId
from fastapi import APIRouter, HTTPException, Form, status, Header, Request
from app.models.login_schemas import LoginUser, OTPRequest, OTPVerifyRequest
from app.database.mongo import (psychiatrist_collection, counselor_collection, patient_collection, admin_collection, db, otp_collection, business_coach_collection, buddy_collection, mentor_collection, sessions_collection, audit_logs_collection, password_resets_collection)
from app.utils.constants import verify_password, hash_password
from app.utils.jwt_tokens import create_access_token, create_refresh_token
from app.utils.encryption import encrypt_token
from app.models.token_schemas import TokenResponse
from pydantic import BaseModel, EmailStr
import os
from twilio.rest import Client
from datetime import datetime, timedelta
from pymongo.errors import PyMongoError
from app.models.login_schemas import ForgotPasswordRequest
from app.utils.jwt_tokens import create_password_reset_token
from app.utils.jwt_tokens import verify_password_reset_token
from app.models.login_schemas import ResetPasswordRequest
from jose import JWTError
from app.utils.email_utils import send_login_email, send_otp_email
from fastapi.responses import HTMLResponse
from jose import JWTError, ExpiredSignatureError
from pymongo.errors import PyMongoError
from app.utils.rate_limiter import limiter, RATE_LIMITS  # ✅ FIXED: Import rate limiter
import random
import string

from app.models.login_schemas import (
    LoginUser,
    ForgotPasswordRequest,
    MobileOTPRequest,
    MobileOTPVerifyRequest
)
from app.database.mongo import (
    psychiatrist_collection, counselor_collection, patient_collection,
    admin_collection, business_coach_collection, buddy_collection, mentor_collection,
)
from app.utils.constants import verify_password, hash_password
from app.utils.jwt_tokens import (
    create_access_token, create_refresh_token,
    create_password_reset_token, verify_password_reset_token,
    decrypt_token
)
from app.models.token_schemas import TokenData, LoginResponse
from app.utils.email_utils import send_login_email
from app.utils.security_utils import hash_token, verify_token

import os
SECRET_KEY = os.getenv("SECRET_KEY")
ALGORITHM = "HS256"

from app.utils.rate_limiter import limiter

router = APIRouter(prefix="/api", tags=["Auth"])


# ✅ Uniform error response (normalized error string)
def _normalize_error_field(err):
    # If an HTTPException was passed, prefer its detail content
    if isinstance(err, HTTPException):
        detail = getattr(err, "detail", None)
        if isinstance(detail, dict):
            return detail.get("error") or detail.get("message") or str(detail)
        return str(detail) if detail is not None else str(err)

    # If a dict-like error was passed, try common keys
    if isinstance(err, dict):
        return err.get("error") or err.get("message") or str(err)

    # Fallback to string representation
    return str(err)

def error_response(status_code: int, message: str, error: str | dict | Exception, errors: list):
    normalized_error = _normalize_error_field(error)
    raise HTTPException(
        status_code=status_code,
        detail={
            "success": False,
            "status": status_code,
            "message": message,
            "data": None,
            "error": normalized_error,
            "errors": errors
        }
    )


# ✅ Uniform success response
def success_response(message: str, data=None):
    return {
        "success": True,
        "status": status.HTTP_200_OK,
        "message": message,
        "data": data,
        "error": None,
        "errors": []
    }


@router.post("/login", response_model=LoginResponse, summary="Universal login for all roles")
@limiter.limit("10/minute")
async def login(request: Request, user: LoginUser):
    try:
        # ✅ SECURITY FIX: Removed debug logging that exposed sensitive user data
        # Only log successful/failed attempts without sensitive details
        
        if not user.role or not user.username or not user.password:
            error_response(
                status.HTTP_422_UNPROCESSABLE_ENTITY,
                "Missing required fields",
                "Required fields: role, username, password",
                ["role, username, or password is missing"]
            )

        role = user.role.strip()
        username = user.username.lower().strip()
        password = user.password

        role_map = {
            "psychiatrist": psychiatrist_collection,
            "counselor": counselor_collection,
            "user": patient_collection,
            "admin": admin_collection,
            "business_coach": business_coach_collection,
            "buddy": buddy_collection,
            "mentor": mentor_collection,
        }
        collection = role_map.get(role)

        if collection is None:
            error_response(
                status.HTTP_400_BAD_REQUEST,
                "Invalid role provided",
                "Role not recognized",
                [f"Invalid role: {role}"]
            )

        # 🔹 Admin login logic
        if role == "admin":
            # Search by username OR email OR phone
            existing_admin = await collection.find_one({
                "$or": [
                    {"username": username},
                    {"email": username},
                    {"phoneNumber": username}
                ],
                "role": "admin"
            })
            
            if not existing_admin:
                error_response(
                    status.HTTP_401_UNAUTHORIZED,
                    "Invalid admin credentials",
                    "No admin account found",
                    ["Invalid admin username/password"]
                )
            
            if not verify_password(password, existing_admin["password"]):
                error_response(
                    status.HTTP_401_UNAUTHORIZED,
                    "Invalid admin credentials",
                    "Password is incorrect",
                    ["Invalid admin username/password"]
                )
            
            user_id = str(existing_admin["_id"])
            user_doc_id = existing_admin["_id"]
            admin_email = existing_admin.get("email", "admin@mha.com")

            token_payload = {"userId": user_id, "email": admin_email, "role": "admin"}
            access_token = create_access_token(token_payload)
            refresh_token = create_refresh_token(token_payload)
            
            # 🔹 Create Session for admin
            user_agent = request.headers.get("user-agent", "Unknown")
            ip_address = request.client.host if request.client else "Unknown"
            
            session_data = {
                "userId": user_id,
                "role": "admin",
                "refreshToken": encrypt_token(refresh_token) if refresh_token else None,
                "userAgent": user_agent,
                "ipAddress": ip_address,
                "fcmToken": user.model_dump().get("fcmToken") if hasattr(user, "model_dump") else None,
                "createdAt": datetime.utcnow(),
                "expiresAt": datetime.utcnow() + timedelta(days=30),
                "isActive": True
            }
            await sessions_collection.insert_one(session_data)

            await collection.update_one(
                {"_id": user_doc_id},
                {"$set": {"refreshToken": refresh_token, "lastLogin": datetime.utcnow()}}
            )

            return success_response(
                "Login successful",
                TokenData(
                    accessToken=access_token,
                    refreshToken=refresh_token,
                    userId=user_id,
                    role="admin"
                )
            )

        # 🔹 Normal login flow - Search by username OR email OR phone
        existing_user = await collection.find_one({
            "$or": [
                {"username": username},
                {"email": username},
                {"phoneNumber": username}
            ],
            "role": role
        })
        if not existing_user:
            error_response(
                status.HTTP_404_NOT_FOUND,
                "User not found",
                "No account matches the provided username and role",
                [f"No user found for username '{username}' and role '{role}'"]
            )

        # 🔹 Account Lockout Check
        lock_until = existing_user.get("lockUntil")
        if lock_until and isinstance(lock_until, datetime):
            if datetime.utcnow() < lock_until:
                remaining_minutes = int((lock_until - datetime.utcnow()).total_seconds() / 60)
                error_response(
                    status.HTTP_403_FORBIDDEN,
                    "Account Locked",
                    f"Too many failed login attempts. Account locked for {remaining_minutes} more minutes.",
                    ["Account temporarily locked"]
                )
            else:
                # Lock expired, reset
                await collection.update_one({"_id": existing_user["_id"]}, {"$set": {"failedLoginAttempts": 0, "lockUntil": None}})

        user_password_hash = existing_user.get("password")
        if not user_password_hash or not verify_password(password, user_password_hash):
            failed_attempts = existing_user.get("failedLoginAttempts", 0) + 1
            update_data = {"failedLoginAttempts": failed_attempts}
            if failed_attempts >= 5:
                update_data["lockUntil"] = datetime.utcnow() + timedelta(minutes=15)
                await collection.update_one({"_id": existing_user["_id"]}, {"$set": update_data})
                error_response(
                    status.HTTP_403_FORBIDDEN,
                    "Account Locked",
                    "Too many failed login attempts. Account locked for 15 minutes.",
                    ["Account temporarily locked"]
                )
            
            await collection.update_one({"_id": existing_user["_id"]}, {"$set": update_data})
            error_response(
                status.HTTP_401_UNAUTHORIZED,
                "Incorrect password",
                "Password does not match our records",
                ["Invalid password"]
            )
            
        # 🔹 Reset failed attempts on success
        await collection.update_one({"_id": existing_user["_id"]}, {"$set": {"failedLoginAttempts": 0, "lockUntil": None}})

        if role in ["psychiatrist", "counselor"]:
            if not existing_user.get("isApproved"):
                error_response(
                    status.HTTP_403_FORBIDDEN,
                    "Account pending approval",
                    "Your professional account is pending admin approval.",
                    ["Account not approved"]
                )
            if existing_user.get("isActive") is False:
                error_response(
                    status.HTTP_403_FORBIDDEN,
                    "Account inactive",
                    "Your account is currently inactive or suspended.",
                    ["Account inactive"]
                )

        role_id_field = {
            "psychiatrist": "doctorId",
            "counselor": "counselorId",
            "user": "patientId",
            "business_coach": "businessCoachId",
            "buddy": "buddyId",
            "mentor": "mentorId",
        }.get(role)
        role_based_id = existing_user.get(role_id_field)

        token_payload = {
            "userId": str(existing_user["_id"]),
            "email": existing_user["email"],
            "role": role,
            "roleUserId": role_based_id
        }

        access_token = create_access_token(token_payload)
        refresh_token = create_refresh_token(token_payload)

        # 🔹 Create Session
        user_agent = request.headers.get("user-agent", "Unknown")
        ip_address = request.client.host if request.client else "Unknown"
        
        session_data = {
            "userId": str(existing_user["_id"]),
            "role": role,
            "refreshToken": encrypt_token(refresh_token) if refresh_token else None,
            "userAgent": user_agent,
            "ipAddress": ip_address,
            "fcmToken": user.model_dump().get("fcmToken") if hasattr(user, "model_dump") else None,
            "createdAt": datetime.utcnow(),
            "expiresAt": datetime.utcnow() + timedelta(days=30),
            "isActive": True
        }
        await sessions_collection.insert_one(session_data)

        await collection.update_one(
            {"_id": existing_user["_id"]},
            {"$set": {"refreshToken": refresh_token, "lastLogin": datetime.utcnow()}}
        )

        return success_response(
            "Login successful",
            TokenData(
                accessToken=access_token,
                refreshToken=refresh_token,
                userId=token_payload["userId"],
                role=role,
                roleUserId=role_based_id
            )
        )

    except PyMongoError as e:
        error_response(
            status.HTTP_500_INTERNAL_SERVER_ERROR,
            "Database error",
            str(e),
            ["MongoDB query failed"]
        )
    except HTTPException:
        raise
    except Exception as e:
        error_response(
            status.HTTP_500_INTERNAL_SERVER_ERROR,
            "Unexpected error during login",
            str(e),
            ["Internal server error"]
        )


@router.post("/logout")
async def logout(authorization: str = Header(None, alias="Authorization")):
    try:
        if not authorization or not authorization.startswith("Bearer "):
            error_response(
                status.HTTP_422_UNPROCESSABLE_ENTITY,
                "Missing or invalid Authorization header",
                "Bearer refresh token not provided",
                ["Authorization header missing or invalid"]
            )

        refresh_token = authorization.split("Bearer ")[-1].strip()
        try:
            payload = decrypt_token(refresh_token)
            user_id = payload.get("userId")
            role = payload.get("role")

            if not user_id or not role:
                error_response(
                    status.HTTP_401_UNAUTHORIZED,
                    "Invalid token",
                    "Token payload missing required fields",
                    ["Invalid token format"]
                )

            collections = {
                "psychiatrist": psychiatrist_collection,
                "counselor": counselor_collection,
                "user": patient_collection,
                "admin": admin_collection,
                "business_coach": business_coach_collection,
                "buddy": buddy_collection,
                "mentor": mentor_collection,
            }
            collection = collections.get(role.lower())
            if collection is None:
                error_response(
                    status.HTTP_400_BAD_REQUEST,
                    "Invalid role",
                    f"Role {role} not recognized",
                    ["Invalid user role"]
                )

            result = await collection.update_one(
                {"_id": ObjectId(user_id)},
                {"$unset": {"refreshToken": ""}}
            )
            # Remove session from sessions_collection
            await sessions_collection.update_many(
                {"userId": user_id},
                {"$set": {"isActive": False}}
            )

            if result.matched_count == 0:
                error_response(
                    status.HTTP_404_NOT_FOUND,
                    "User not found",
                    f"No {role} found with ID {user_id}",
                    ["User not found"]
                )

            return success_response("Logged out successfully", None)

        except Exception as e:
            error_response(
                status.HTTP_401_UNAUTHORIZED,
                "Invalid token",
                str(e),
                ["Token validation failed"]
            )

    except Exception as e:
        error_response(
            status.HTTP_500_INTERNAL_SERVER_ERROR,
            "Logout failed",
            str(e),
            ["Unexpected error during logout"]
        )


@router.post("/forgot-password")
async def forgot_password(request: ForgotPasswordRequest):
    try:
        user, _ = await find_user_by_email(request.email)
        if not user:
            error_response(
                status.HTTP_404_NOT_FOUND,
                "User not found",
                "No account registered with this email",
                [f"No user found with email '{request.email}'"]
            )

        token = create_password_reset_token(request.email)
        
        # Store for single-use verification
        await password_resets_collection.insert_one({
            "email": request.email,
            "token": token,
            "createdAt": datetime.utcnow(),
            "expiresAt": datetime.utcnow() + timedelta(hours=1),
            "isUsed": False
        })

        base_url = os.getenv("APP_BASE_URL", "http://127.0.0.1:8000")
        reset_link = f"{base_url}/api/reset-password?token={token}"

        email_body = f"""
        Hello {user['firstName']},

        Click the link below to reset your password:
        {reset_link}

        This link will expire in 1 hour.
        """

        await send_login_email(
            to_email=request.email,
            name=user['firstName'],
            login_id="Password Reset Link",
            password=email_body
        )

        return success_response("Password reset link sent to your email", None)

    except Exception as e:
        error_response(
            status.HTTP_500_INTERNAL_SERVER_ERROR,
            "Failed to send password reset link",
            str(e),
            ["Unexpected error in forgot-password"]
        )


async def find_user_by_email(email: str):
    for collection in [patient_collection, psychiatrist_collection, counselor_collection]:
        user = await collection.find_one({"email": email})
        if user:
            return user, collection
    return None, None


async def update_user_password(email: str, hashed_password: str):
    user, collection = await find_user_by_email(email)
    if not user:
        error_response(
            status.HTTP_404_NOT_FOUND,
            "User not found",
            "No account registered with this email",
            [f"No user found with email '{email}'"]
        )
    await collection.update_one({"email": email}, {"$set": {"password": hashed_password}})


@router.get("/reset-password", response_class=HTMLResponse)
async def show_reset_password_form(token: str):
    html_content = f"""
    <html>
        <body>
            <h2>Reset Password</h2>
            <form action="/api/reset-password" method="POST">
                <input type="hidden" name="token" value="{token}">
                <input type="password" name="new_password" placeholder="New Password" required>
                <input type="password" name="confirm_password" placeholder="Confirm Password" required>
                <button type="submit">Reset Password</button>
            </form>
        </body>
    </html>
    """
    return HTMLResponse(content=html_content)


@router.post("/reset-password")
async def reset_password(
    token: str = Form(...),
    new_password: str = Form(...),
    confirm_password: str = Form(...)
):
    try:
        if new_password != confirm_password:
            error_response(
                status.HTTP_400_BAD_REQUEST,
                "Password mismatch",
                "New password and confirm password do not match",
                ["Passwords do not match"]
            )

        email = verify_password_reset_token(token)
        if not email:
            error_response(
                status.HTTP_400_BAD_REQUEST,
                "Invalid or expired token",
                "Password reset link is invalid or expired",
                ["Invalid or expired token"]
            )

        # Enforce atomic single use
        reset_record = await password_resets_collection.find_one_and_update(
            {"token": token, "email": email, "isUsed": False},
            {"$set": {"isUsed": True, "usedAt": datetime.utcnow()}},
        )
        if not reset_record:
            error_response(
                status.HTTP_400_BAD_REQUEST,
                "Invalid or expired token",
                "Password reset link has already been used or is invalid.",
                ["Token already used"]
            )

        hashed_password = hash_password(new_password)
        await update_user_password(email, hashed_password)

        # Mark token as used
        await password_resets_collection.update_one({"_id": reset_record["_id"]}, {"$set": {"isUsed": True}})

        return success_response("Password updated successfully", None)

    except Exception as e:
        error_response(
            status.HTTP_500_INTERNAL_SERVER_ERROR,
            "Failed to reset password",
            str(e),
            ["Unexpected error in reset-password"]
        )


# ✅ OTP Helper Function
def generate_otp(length: int = 6) -> str:
    """Generate a random 6-digit OTP"""
    return ''.join(random.choices(string.digits, k=length))


# ✅ OTP Request Endpoint
@router.post("/otp/send", summary="Send an OTP via email to a user")
@limiter.limit("5/minute")
async def request_otp(request: Request, otp_req: OTPRequest):
    """
    Request OTP for login verification
    Step 1: User provides username, password, and role
    Step 2: Credentials validated, OTP sent to email
    """
    try:
        if not otp_req.role or not otp_req.username or not otp_req.password:
            error_response(
                status.HTTP_422_UNPROCESSABLE_ENTITY,
                "Missing required fields",
                "Required fields: role, username, password",
                ["role, username, or password is missing"]
            )

        role = otp_req.role.strip()
        username = otp_req.username.lower().strip()
        password = otp_req.password

        role_map = {
            "psychiatrist": psychiatrist_collection,
            "counselor": counselor_collection,
            "user": patient_collection,
            "admin": admin_collection,
            "business_coach": business_coach_collection,
            "buddy": buddy_collection,
            "mentor": mentor_collection,
        }
        collection = role_map.get(role)

        if collection is None:
            error_response(
                status.HTTP_400_BAD_REQUEST,
                "Invalid role provided",
                "Role not recognized",
                [f"Invalid role: {role}"]
            )

        # Find user by username, email, or phone
        existing_user = await collection.find_one({
            "$or": [
                {"username": username},
                {"email": username},
                {"phoneNumber": username}
            ],
            "role": role
        })

        if not existing_user:
            error_response(
                status.HTTP_404_NOT_FOUND,
                "User not found",
                "No account matches the provided username and role",
                [f"No user found for username '{username}' and role '{role}'"]
            )

        # Verify password safely (handles passwordless/OAuth accounts)
        stored_password = existing_user.get("password")
        if not stored_password or not verify_password(password, stored_password):
            error_response(
                status.HTTP_401_UNAUTHORIZED,
                "Incorrect password",
                "Password does not match our records",
                ["Invalid password"]
            )

        # Generate OTP
        otp = generate_otp()
        user_email = existing_user.get("email")
        user_name = existing_user.get("firstName", "User")

        # Store OTP in database with 10-minute expiry
        await otp_collection.insert_one({
            "username": username,
            "role": role,
            "userId": str(existing_user["_id"]),
            "otp": otp,
            "email": user_email,
            "createdAt": datetime.utcnow(),
            "expiresAt": datetime.utcnow() + timedelta(minutes=10),
            "isUsed": False
        })

        # Send OTP email
        email_sent = await send_otp_email(
            to_email=user_email,
            otp=otp,
            firstName=user_name
        )

        if not email_sent:
            error_response(
                status.HTTP_500_INTERNAL_SERVER_ERROR,
                "Failed to send OTP",
                "Could not send OTP email",
                ["Email service error"]
            )

        return success_response(
            "OTP sent to your email",
            {
                "message": f"OTP sent to {user_email}",
                "expiresIn": 600  # 10 minutes in seconds
            }
        )

    except PyMongoError as e:
        error_response(
            status.HTTP_500_INTERNAL_SERVER_ERROR,
            "Database error",
            str(e),
            ["MongoDB query failed"]
        )
    except HTTPException:
        raise
    except Exception as e:
        error_response(
            status.HTTP_500_INTERNAL_SERVER_ERROR,
            "Unexpected error during OTP request",
            str(e),
            ["Internal server error"]
        )


# ✅ OTP Verify Endpoint
@router.post("/otp/verify", summary="Verify an OTP and login")
@limiter.limit("10/minute")
async def verify_otp(request: Request, otp_verify: OTPVerifyRequest):
    """
    Verify OTP and return access/refresh tokens
    Step 2: User provides username, role, and OTP
    Step 3: OTP validated, tokens returned
    """
    try:
        if not otp_verify.role or not otp_verify.username or not otp_verify.otp:
            error_response(
                status.HTTP_422_UNPROCESSABLE_ENTITY,
                "Missing required fields",
                "Required fields: role, username, otp",
                ["role, username, or otp is missing"]
            )

        role = otp_verify.role.strip()
        username = otp_verify.username.lower().strip()
        otp = otp_verify.otp.strip()

        # Atomically claim OTP record so concurrent requests cannot reuse it
        otp_record = await otp_collection.find_one_and_update(
            {
                "username": username,
                "role": role,
                "otp": otp,
                "isUsed": False,
                "expiresAt": {"$gt": datetime.utcnow()}
            },
            {"$set": {"isUsed": True}}
        )

        if not otp_record:
            error_response(
                status.HTTP_401_UNAUTHORIZED,
                "Invalid or expired OTP",
                "OTP is incorrect, expired, or already used",
                ["OTP verification failed"]
            )

        # Get user data
        role_map = {
            "psychiatrist": psychiatrist_collection,
            "counselor": counselor_collection,
            "user": patient_collection,
            "admin": admin_collection,
            "business_coach": business_coach_collection,
            "buddy": buddy_collection,
            "mentor": mentor_collection,
        }
        collection = role_map.get(role)

        existing_user = await collection.find_one({"_id": ObjectId(otp_record["userId"])})

        if not existing_user:
            error_response(
                status.HTTP_404_NOT_FOUND,
                "User not found",
                "User account not found",
                ["User not found"]
            )

        if role in ["psychiatrist", "counselor"]:
            if not existing_user.get("isApproved"):
                error_response(
                    status.HTTP_403_FORBIDDEN,
                    "Account pending approval",
                    "Your professional account is pending admin approval.",
                    ["Account not approved"]
                )
            if existing_user.get("isActive") is False:
                error_response(
                    status.HTTP_403_FORBIDDEN,
                    "Account inactive",
                    "Your account is currently inactive or suspended.",
                    ["Account inactive"]
                )

        # Get role-based ID
        role_id_field = {
            "psychiatrist": "doctorId",
            "counselor": "counselorId",
            "user": "patientId",
            "business_coach": "businessCoachId",
            "buddy": "buddyId",
            "mentor": "mentorId",
        }.get(role)
        role_based_id = existing_user.get(role_id_field)

        # Create tokens
        token_payload = {
            "userId": str(existing_user["_id"]),
            "email": existing_user["email"],
            "role": role,
            "roleUserId": role_based_id
        }

        access_token = create_access_token(token_payload)
        refresh_token = create_refresh_token(token_payload)

        # 🔹 Create Session
        user_agent = request.headers.get("user-agent", "Unknown")
        ip_address = request.client.host if request.client else "Unknown"
        
        session_data = {
            "userId": str(existing_user["_id"]),
            "role": role,
            "refreshToken": encrypt_token(refresh_token) if refresh_token else None,
            "userAgent": user_agent,
            "ipAddress": ip_address,
            "fcmToken": otp_verify.model_dump().get("fcmToken") if hasattr(otp_verify, "model_dump") else None,
            "createdAt": datetime.utcnow(),
            "expiresAt": datetime.utcnow() + timedelta(days=30),
            "isActive": True
        }
        await sessions_collection.insert_one(session_data)

        # Update user with refresh token
        await collection.update_one(
            {"_id": existing_user["_id"]},
            {"$set": {"refreshToken": refresh_token, "lastLogin": datetime.utcnow()}}
        )

        # Clean up old OTPs for this user (optional)
        await otp_collection.delete_many({
            "userId": otp_record["userId"],
            "isUsed": True,
            "expiresAt": {"$lt": datetime.utcnow()}
        })

        return success_response(
            "Login successful",
            {
                "accessToken": access_token,
                "refreshToken": refresh_token,
                "userId": token_payload["userId"],
                "role": role,
                "roleUserId": role_based_id
            }
        )

    except PyMongoError as e:
        error_response(
            status.HTTP_500_INTERNAL_SERVER_ERROR,
            "Database error",
            str(e),
            ["MongoDB query failed"]
        )
    except HTTPException:
        raise
    except Exception as e:
        return error_response(
            status.HTTP_500_INTERNAL_SERVER_ERROR,
            "Unexpected error during OTP verification",
            str(e),
            ["Internal server error"]
        )


@router.post("/otp/send-mobile", summary="Send an OTP via SMS to a user")
@limiter.limit("5/minute")
async def request_mobile_otp(request: Request, otp_req: MobileOTPRequest):
    try:
        role = otp_req.role.strip()
        phone = otp_req.phoneNumber.strip()

        role_map = {
            "psychiatrist": psychiatrist_collection,
            "counselor": counselor_collection,
            "user": patient_collection,
            "admin": admin_collection,
            "business_coach": business_coach_collection,
            "buddy": buddy_collection,
            "mentor": mentor_collection,
        }
        collection = role_map.get(role)

        if collection is None:
            error_response(status.HTTP_400_BAD_REQUEST, "Invalid role provided", "Role not recognized", [f"Invalid role: {role}"])

        existing_user = await collection.find_one({"phoneNumber": phone, "role": role})

        if not existing_user:
            error_response(status.HTTP_404_NOT_FOUND, "User not found", "No account matches the provided mobile number and role", [f"No user found"])

        # Generate and hash OTP
        otp = generate_otp()
        hashed_otp = hash_token(otp)

        # Store OTP in database
        await otp_collection.insert_one({
            "phoneNumber": phone,
            "role": role,
            "userId": str(existing_user["_id"]),
            "otp": hashed_otp,
            "createdAt": datetime.utcnow(),
            "expiresAt": datetime.utcnow() + timedelta(minutes=5),
            "attempts": 0,
            "isUsed": False
        })

        # Send SMS via Twilio Gateway
        twilio_sid = os.getenv("TWILIO_ACCOUNT_SID")
        twilio_token = os.getenv("TWILIO_AUTH_TOKEN")
        twilio_phone = os.getenv("TWILIO_PHONE_NUMBER")
        
        if twilio_sid and twilio_token and twilio_phone:
            try:
                client = Client(twilio_sid, twilio_token)
                message = client.messages.create(
                    body=f"Your NIVARA authentication OTP is: {otp}. It will expire in 5 minutes. Do not share this with anyone.",
                    from_=twilio_phone,
                    to=phone
                )
                print(f"--- SMS SENT: Message SID {message.sid} to {phone} ---")
            except Exception as e:
                print(f"--- TWILIO SMS ERROR: {e} ---")
        else:
            print(f"--- SMS SIMULATION (Twilio keys missing): OTP for {phone} is {otp} ---")

        return success_response("OTP sent to mobile", {"expiresIn": 300})

    except Exception as e:
        error_response(status.HTTP_500_INTERNAL_SERVER_ERROR, "Unexpected error", str(e), ["Internal error"])

@router.post("/otp/verify-mobile", summary="Verify Mobile OTP and login")
@limiter.limit("10/minute")
async def verify_mobile_otp(request: Request, otp_verify: MobileOTPVerifyRequest):
    try:
        role = otp_verify.role.strip()
        phone = otp_verify.phoneNumber.strip()
        otp_input = otp_verify.otp.strip()

        # Find latest OTP record
        otp_record = await otp_collection.find_one(
            {"phoneNumber": phone, "role": role, "isUsed": False, "expiresAt": {"$gt": datetime.utcnow()}},
            sort=[("createdAt", -1)]
        )

        if not otp_record:
            error_response(status.HTTP_401_UNAUTHORIZED, "Invalid or expired OTP", "OTP is incorrect, expired, or already used", ["OTP failed"])

        # Check attempts
        attempts = otp_record.get("attempts", 0)
        if attempts >= 3:
            error_response(status.HTTP_403_FORBIDDEN, "Too many attempts", "Maximum OTP attempts reached", ["OTP blocked"])

        # Verify hash
        if not verify_token(otp_input, otp_record["otp"]):
            await otp_collection.update_one({"_id": otp_record["_id"]}, {"$inc": {"attempts": 1}})
            error_response(status.HTTP_401_UNAUTHORIZED, "Invalid OTP", "OTP does not match", ["OTP mismatch"])

        claimed_otp = await otp_collection.find_one_and_update(
            {"_id": otp_record["_id"], "isUsed": False},
            {"$set": {"isUsed": True}}
        )
        if not claimed_otp:
            error_response(status.HTTP_401_UNAUTHORIZED, "Invalid or expired OTP", "OTP already used", ["OTP already used"])

        # Get user
        role_map = {"psychiatrist": psychiatrist_collection, "counselor": counselor_collection, "user": patient_collection, "admin": admin_collection, "business_coach": business_coach_collection, "buddy": buddy_collection, "mentor": mentor_collection}
        collection = role_map.get(role)
        existing_user = await collection.find_one({"_id": ObjectId(otp_record["userId"])}) if collection is not None else None
        if not existing_user:
            error_response(status.HTTP_404_NOT_FOUND, "User not found", "Account no longer exists", ["User not found"])

        role_id_field = {"psychiatrist": "doctorId", "counselor": "counselorId", "user": "patientId", "business_coach": "businessCoachId", "buddy": "buddyId", "mentor": "mentorId"}.get(role)
        role_based_id = existing_user.get(role_id_field)

        token_payload = {"userId": str(existing_user["_id"]), "email": existing_user.get("email", ""), "role": role, "roleUserId": role_based_id}

        access_token = create_access_token(token_payload)
        refresh_token = create_refresh_token(token_payload)

        # 🔹 Create Session
        user_agent = request.headers.get("user-agent", "Unknown")
        ip_address = request.client.host if request.client else "Unknown"
        
        session_data = {
            "userId": str(existing_user["_id"]),
            "role": role,
            "refreshToken": encrypt_token(refresh_token) if refresh_token else None,
            "userAgent": user_agent,
            "ipAddress": ip_address,
            "fcmToken": otp_verify.fcmToken,
            "createdAt": datetime.utcnow(),
            "expiresAt": datetime.utcnow() + timedelta(days=30),
            "isActive": True
        }
        await sessions_collection.insert_one(session_data)

        await collection.update_one({"_id": existing_user["_id"]}, {"$set": {"refreshToken": refresh_token, "lastLogin": datetime.utcnow(), "failedLoginAttempts": 0, "lockUntil": None}})

        return success_response("Login successful", {"accessToken": access_token, "refreshToken": refresh_token, "userId": token_payload["userId"], "role": role, "roleUserId": role_based_id})

    except Exception as e:
        error_response(status.HTTP_500_INTERNAL_SERVER_ERROR, "Unexpected error", str(e), ["Internal error"])
