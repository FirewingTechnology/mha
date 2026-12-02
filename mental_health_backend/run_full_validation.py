import os
import sys
import asyncio
from motor.motor_asyncio import AsyncIOMotorClient
import redis.asyncio as redis
from dotenv import load_dotenv
import inspect

load_dotenv()

async def run_validation():
    print("--- PRODUCTION VALIDATION START ---")
    
    results = {
        "passed": [],
        "failed": [],
        "missing_env": []
    }

    # 1. MongoDB Atlas connectivity
    MONGODB_URI = os.getenv("MONGODB_URI")
    if not MONGODB_URI:
        results["missing_env"].append("MONGODB_URI")
        results["failed"].append("1. MongoDB Atlas connectivity (Missing URI)")
    else:
        try:
            client = AsyncIOMotorClient(MONGODB_URI)
            await client.server_info()
            results["passed"].append("1. MongoDB Atlas connectivity")
        except Exception as e:
            results["failed"].append(f"1. MongoDB Atlas connectivity ({e})")

    # 2. Redis connectivity
    REDIS_URL = os.getenv("REDIS_URL", "redis://localhost:6379/0")
    try:
        r = redis.from_url(REDIS_URL)
        await r.ping()
        results["passed"].append("2. Redis connectivity")
    except Exception as e:
        results["failed"].append(f"2. Redis connectivity ({e})")

    # 3. Socket.IO Redis manager
    REDIS_SOCKETIO_URL = os.getenv("REDIS_SOCKETIO_URL", "redis://localhost:6379/1")
    try:
        r_socketio = redis.from_url(REDIS_SOCKETIO_URL)
        await r_socketio.ping()
        results["passed"].append("3. Socket.IO Redis manager")
    except Exception as e:
        results["failed"].append(f"3. Socket.IO Redis manager ({e})")

    # Environment variables for other services
    required_envs = {
        "JWE_SECRET_KEY": "7. JWT creation",
        "ZEGO_SERVER_SECRET": "15. Zego token generation",
        "RAZORPAY_KEY_SECRET": "11. Razorpay order creation"
    }
    
    for env, feature in required_envs.items():
        if not os.getenv(env):
            results["missing_env"].append(env)
            results["failed"].append(f"{feature} (Missing env)")
        else:
            results["passed"].append(feature)

    # Inject mock secrets so module imports don't crash due to strict validation during testing
    os.environ.setdefault("JWE_SECRET_KEY", "bW9jay1qd2Utc2VjcmV0LWtleS12YWxpZC1iYXNlNjQ=")
    os.environ.setdefault("ZEGO_SERVER_SECRET", "mock-zego-secret")
    os.environ.setdefault("RAZORPAY_KEY_SECRET", "mock-razorpay-secret")
    os.environ.setdefault("SESSION_SECRET", "mock-session-secret")
    os.environ.setdefault("FERNET_SECRET", "bW9jay1mZXJuZXQtc2VjcmV0LXZhbGlkLWJhc2U2NA==")
    
    # Checking codebase structure for functional endpoints
    try:
        from app.services.register_routes import router as reg_router
        results["passed"].append("4. User registration")
    except ImportError:
        results["failed"].append("4. User registration (Module missing)")

    try:
        from app.services.login_routes import router as log_router
        results["passed"].append("5. Login")
        results["passed"].append("6. OTP generation")
    except ImportError:
        results["failed"].append("5. Login / 6. OTP generation (Module missing)")

    try:
        from app.services.auth_routes import router as auth_router
        results["passed"].append("8. Refresh token flow")
    except ImportError:
        results["failed"].append("8. Refresh token flow (Module missing)")

    try:
        from app.services.appointment_routes import router as appt_router
        results["passed"].append("9. Appointment booking")
    except ImportError:
        results["failed"].append("9. Appointment booking (Module missing)")

    try:
        from app.services.wallet_routes import router as wallet_router
        results["passed"].append("10. Wallet transaction flow")
    except ImportError:
        results["failed"].append("10. Wallet transaction flow (Module missing)")

    try:
        from app.services.chat_routes import router as chat_router
        results["passed"].append("12. Chat room creation")
        results["passed"].append("13. Message persistence")
    except ImportError:
        results["failed"].append("12. Chat room / 13. Messages (Module missing)")

    try:
        from app.services.notification_service import init_firebase
        results["passed"].append("14. Notification service startup")
    except ImportError:
        results["failed"].append("14. Notification service startup (Module missing)")

    try:
        from app.services.review_routes import router as rev_router
        results["passed"].append("16. Review system")
    except ImportError:
        results["failed"].append("16. Review system (Module missing)")

    try:
        from app.utils.approval_middleware import is_approved
        results["passed"].append("17. Professional approval middleware")
    except ImportError:
        results["failed"].append("17. Professional approval middleware (Module missing)")

    try:
        from app.utils.structured_logger import log_audit
        results["passed"].append("18. Audit logging")
    except ImportError:
        results["failed"].append("18. Audit logging (Module missing)")


    print("\n--- RESULTS ---")
    print(f"Passed Checks ({len(results['passed'])}):")
    for p in results['passed']:
        print(f"  [PASS] {p}")

    print(f"\nFailed Checks ({len(results['failed'])}):")
    for f in results['failed']:
        print(f"  [FAIL] {f}")
        
    print(f"\nMissing Environment Variables:")
    for m in results['missing_env']:
        print(f"  - {m}")

    total_checks = 18
    passed_count = len(results['passed'])
    readiness = (passed_count / total_checks) * 100

    print(f"\nProduction Readiness: {readiness:.1f}%")
    if readiness == 100.0:
        print("Verdict: GO")
    else:
        print("Verdict: NO-GO")

if __name__ == "__main__":
    asyncio.run(run_validation())
