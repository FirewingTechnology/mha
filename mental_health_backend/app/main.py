from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from starlette.middleware.sessions import SessionMiddleware
from fastapi.exceptions import RequestValidationError
from pydantic import ValidationError
from starlette.exceptions import HTTPException as StarletteHTTPException
import os
import sentry_sdk
from app.utils.structured_logger import logging_middleware, logger

# ----------------- Internal Imports -----------------
from app.database.mongo import db  
from app.utils import error_response
from app.utils.rate_limiter import limiter, rate_limit_error_handler
from slowapi.errors import RateLimitExceeded

# Socket.IO setup
from app.services.chat_routes import socket_app, register_socket_startup
import app.services.zego_socket

# Routers
from app.services.register_routes import router as register_router
from app.services.login_routes import router as login_router
from app.services.return_response import router as return_response
from app.services.doctor_routes import router as psychiatrist_router
from app.services.assesment_routes import router as assesment_router
from app.services.appointment_routes import router as appointment_router
from app.services.appointment_request_routes import router as appointment_request_router
from app.services.departemt_routes import router as department_router
from app.services.payment_hardened_routes import router as payment_router
from app.services.patient_route import router as patient_router
from app.services.counselor_routes import router as counselor_router
from app.services.auth_routes import router as auth_router
from app.services.counselor_earning import router as counselor_earning
from app.services.doctor_earning import router as psychiatrist_earning
from app.services.room_routes import router as room_router
from app.services.prescription_routes import router as prescription_routes
from app.services.medicine_route import router as medicine_routes
from app.services.admin_history_routes import router as adminhistory
from app.services.user_routes import router as user_routes
from app.services.status_route import router as status_routes
from app.services.call_meet_routes import router as call_meet_router
from app.services.googlemeet_routes import router as googlemeet_router
from app.services.reset_password_user import router as reset_password_user
from app.services.doctor_history_routes import router as psychiatrist_history_router
from app.services.counselor_history_routes import router as counselor_history_router
from app.services.address import router as address_router
from app.services.doctor_availability_routes import router as psychiatrist_availability_router
from app.services.counselor_availability_routes import router as counselor_availability_router  # ✅ FIXED: Corrected import from typo file
from app.services.wallet_routes import router as wallet_router
from app.services.video_call_history_routes import router as video_call_history_router
from app.services.google_route import router as google_router
from app.services.reset_password_user import router as change_password_user
from app.services.admin_update_route import router as admin_update_router
from app.services.review_routes import router as review_router
from app.services.consultation_rate_routes import router as consultation_rate_router
from app.services.self_talk_routes import router as self_talk_router  # ✅ NEW: Self-talk AI feature
from app.services.professionals_routes import router as professionals_router  # ✅ NEW: Unified professionals endpoint
from app.services.todo_routes import router as todo_router  # ✅ NEW: TODO management system
from app.services.fcm_routes import router as fcm_router  # ✅ NEW: FCM Notification endpoints
from app.services.wellness_routes import router as wellness_router  # ✅ NEW: Wellness Tracking
from app.services.chat_rest_routes import router as chat_rest_router
from app.services.admin_control_routes import router as admin_control_router  # ✅ NIVARA Control Center
from app.services.admin_analytics_routes import router as admin_analytics_router  # ✅ NEW: Phase 2 Enterprise Analytics
from app.services.admin_operations_routes import router as admin_operations_router  # ✅ NEW: Phase 3 Operations
from app.services.admin_support_routes import router as admin_support_router        # ✅ NEW: Phase 4 Support CRM
from app.services.admin_cms_routes import router as admin_cms_router                # ✅ NEW: Phase 4 Content CMS
from app.services.admin_broadcast_routes import router as admin_broadcast_router    # ✅ NEW: Phase 4 Comms
from app.services.admin_founder_ai_routes import router as admin_founder_ai_router  # ✅ NEW: Phase 4 Founder AI
from app.services.admin_compliance_routes import router as admin_compliance_router  # ✅ NEW: Phase 5 Compliance
from app.services.admin_search_routes import router as admin_search_router          # ✅ NEW: Phase 5 Global Search
from app.services.admin_fraud_routes import router as admin_fraud_router            # ✅ NEW: Phase 5 Fraud Engine
from app.services.admin_warehouse_routes import router as admin_warehouse_router    # ✅ NEW: Phase 5 Data Warehouse
from app.services.live_session_routes import router as live_session_router          # ✅ NEW: Live Session Engine
from app.services.queue_routes import router as queue_router                        # ✅ NEW: Live Queue System
from app.services.settlement_routes import router as settlement_router              # ✅ NEW: Phase 5 Settlement Engine
from app.services.ceo_analytics_routes import router as ceo_analytics_router        # ✅ NEW: Phase 5 CEO Dashboard
from app.services.commission_routes import router as commission_router              # ✅ NEW: Phase 5 Commission Engine
from app.services.wallet_hold_routes import router as wallet_hold_router            # ✅ NEW: Phase 5 Wallet Holds
from app.services.expert_analytics_routes import router as expert_analytics_router  # ✅ NEW: Phase 5 Expert Dashboard
from app.services.pricing_routes import router as pricing_router                    # ✅ NEW: Phase 5 Pricing Engine
from app.services.ai_recommendation_routes import router as ai_recommendation_router # ✅ NEW: Phase 6 AI Matchmaking
from app.services.ai_consultation_routes import router as ai_consultation_router    # ✅ NEW: Phase 6 AI Pre/Post Consult
from app.services.creator_routes import router as creator_router                    # ✅ NEW: Phase 6 Creator Economy
from app.services.enterprise_routes import router as enterprise_router              # ✅ NEW: Phase 6 Enterprise Platform
from app.services.global_search_routes import router as global_search_router        # ✅ NEW: Phase 6 Global Search
from app.services.rbac_routes import router as rbac_router                          # ✅ NEW: Phase 7 RBAC 2.0
from app.services.api_platform_routes import router as api_platform_router          # ✅ NEW: Phase 7 API Keys
from app.services.workflow_routes import router as workflow_router                  # ✅ NEW: Phase 7 Workflows
from app.services.founder_os_routes import router as founder_os_router              # ✅ NEW: Phase 7 Founder OS Dashboard
from app.services.emotion_engine_routes import router as emotion_engine_router        # ✅ NIVARA V8: Emotion Engine
from app.services.crisis_risk_engine_routes import router as crisis_risk_engine_router  # ✅ NIVARA V8: Risk Engine
from app.services.ai_journal_routes import router as ai_journal_router                # ✅ NIVARA V8: AI Journal
from app.services.recovery_timeline_routes import router as recovery_timeline_router    # ✅ NIVARA V8: Recovery Engine
from app.services.ai_expert_matcher_routes import router as ai_expert_matcher_router    # ✅ NIVARA V8: AI Expert Matcher
from app.services.self_healing_routes import router as self_healing_router              # ✅ NIVARA V8: Self Healing Hub
from app.services.ai_life_memory_routes import router as ai_life_memory_router          # ✅ NIVARA V9: AI Life Memory
from app.services.digital_twin_routes import router as digital_twin_router              # ✅ NIVARA V9: Digital Emotional Twin
from app.services.recovery_coach_routes import router as recovery_coach_router          # ✅ NIVARA V9: Recovery Coach
from app.services.wellness_feed_routes import router as wellness_feed_router            # ✅ NIVARA V9: Wellness Feed
from app.services.therapist_workspace_routes import router as therapist_workspace_router  # ✅ NIVARA V9: Therapist Workspace
from app.services.family_mode_routes import router as family_mode_router                # ✅ NIVARA V9: Family Mode
from app.services.emotion_music_routes import router as emotion_music_router            # ✅ NIVARA V9: Emotion Music
from app.utils.tenant_middleware import TenantMiddleware                            # ✅ NEW: Phase 7 Middleware
#---------------------------------------------------------
from pydantic import ValidationError
from fastapi.exceptions import RequestValidationError
from starlette.exceptions import HTTPException as StarletteHTTPException
from app.utils import error_response
from starlette.middleware.sessions import SessionMiddleware
import os
#---------------------------------------------------------

# -----------------------
# App setup & Sentry
# -----------------------
sentry_dsn = os.getenv("SENTRY_DSN")
if sentry_dsn:
    sentry_sdk.init(
        dsn=sentry_dsn,
        traces_sample_rate=1.0,
        profiles_sample_rate=1.0,
    )
    logger.info("✅ Sentry initialized")

# Create FastAPI instance
app = FastAPI(
    title="Mental Health API",
    description="API for managing mental health services, appointments, live sessions, AI consulting, and Multi-Tenant SaaS.",
    version="2.7.0"
)

# Add Multi-Tenant Middleware
app.add_middleware(TenantMiddleware)

app.state.limiter = limiter
app.add_exception_handler(RateLimitExceeded, rate_limit_error_handler)
app.middleware("http")(logging_middleware)

# Mount Socket.IO
app.mount("/socket.io", socket_app)
register_socket_startup(app)

# -----------------------
# Session Middleware & Security Configuration Validation
# -----------------------
from app.config.security_config import validate_security_configuration, validate_string_secret, is_production

validate_security_configuration()
session_secret = validate_string_secret("SESSION_SECRET", os.getenv("SESSION_SECRET"), is_production(), min_len=32)

app.add_middleware(
    SessionMiddleware,
    secret_key=session_secret
)

# -----------------------
# CORS Configuration (SECURITY: Whitelist only required origins)
# -----------------------
# ✅ FIXED: No longer allows all origins
allowed_origins = os.getenv("ALLOWED_ORIGINS", "http://localhost:3000,http://localhost:3001").split(",")

# If development mode, add localhost variants and regex
allow_origin_regex = None
if os.getenv("ENVIRONMENT") != "production":
    dev_origins = [
        "http://localhost:3000",
        "http://localhost:3001",
        "http://localhost:8000",
        "http://127.0.0.1:3000",
        "http://127.0.0.1:3001",
    ]
    allowed_origins.extend([o for o in dev_origins if o not in allowed_origins])
    # Allow any localhost port in dev
    allow_origin_regex = r"^https?://(localhost|127\.0\.0\.1)(:\d+)?$"

logger.info(f"✅ CORS configured for origins: {allowed_origins}")

# ✅ CORS Middleware - Added before other middlewares
cors_kwargs = {
    "allow_origins": allowed_origins,
    "allow_credentials": True,
    "allow_methods": ["GET", "POST", "PUT", "DELETE", "PATCH", "OPTIONS"],
    "allow_headers": ["Content-Type", "Authorization", "Accept"],
    "expose_headers": ["Content-Type", "Authorization"],
    "max_age": 3600,
}
if allow_origin_regex:
    cors_kwargs["allow_origin_regex"] = allow_origin_regex

app.add_middleware(
    CORSMiddleware,
    **cors_kwargs
)

# ✅ FIXED: Add rate limiting with CORS preflight skip
from app.utils.rate_limiter import limiter
from slowapi.errors import RateLimitExceeded
from slowapi.middleware import SlowAPIMiddleware
from app.utils.rate_limiter import rate_limit_error_handler

app.state.limiter = limiter

# Add SlowAPI middleware to handle rate limiting
app.add_middleware(SlowAPIMiddleware)

# -----------------------
# Exception Handlers
# -----------------------
app.add_exception_handler(RateLimitExceeded, rate_limit_error_handler)
app.add_exception_handler(RequestValidationError, error_response.validation_exception_handler)
app.add_exception_handler(ValidationError, error_response.validation_exception_handler)
app.add_exception_handler(StarletteHTTPException, error_response.http_exception_handler)
app.add_exception_handler(Exception, error_response.generic_exception_handler)

# -----------------------
# Startup Event
# -----------------------
@app.on_event("startup")
async def startup_event():
    import asyncio
    from app.services.notification_service import init_firebase
    from app.services.notification_worker import process_notifications
    from app.services.ping_engine import ping_loop
    from app.database.mongo_indexes import create_indexes
    try:
        # Check database connection
        collections = await db.list_collection_names()
        logger.info(f"✅ Connected to MongoDB database: '{db.name}'")
        logger.info(f"   Existing collections: {collections}")
        init_firebase()
        
        # Start notification worker in background
        asyncio.create_task(process_notifications())
        logger.info("✅ Notification worker started")
        
        # Start Ping Engine
        asyncio.create_task(ping_loop())
        logger.info("✅ Ping Engine started")
        
        # Ensure all indexes exist
        await create_indexes()
        logger.info("✅ MongoDB Indexes ensured")
    except Exception as e:
        logger.error(f"❌ Failed to start background services: {str(e)}")

@app.on_event("shutdown")
async def shutdown_event():
    try:
        from app.db.postgres.session import close_postgres_engine
        await close_postgres_engine()
    except Exception as e:
        logger.error(f"Error during shutdown: {e}")

# -----------------------
# Root Route
# -----------------------
@app.get("/")
async def root():
    return {"status": 200, "message": "Welcome to the Mental Health Management API!"}

# -----------------------
# Health Monitoring
# -----------------------
@app.get("/health")
async def health_check():
    from app.database.mongo import client
    from app.database.redis_client import redis_manager
    from app.db.postgres.session import is_postgres_healthy
    
    mongo_status = "healthy"
    try:
        await client.server_info()
    except Exception:
        mongo_status = "unhealthy"
        
    redis_status = "healthy" if await redis_manager.is_healthy() else "unhealthy"
    
    pg_configured = bool(os.getenv("DATABASE_URL") or os.getenv("POSTGRES_HOST"))
    pg_status = "healthy" if (await is_postgres_healthy() if pg_configured else True) else "unhealthy"
    
    overall_status = "ok" if (mongo_status == "healthy" and pg_status == "healthy") else "degraded"
    
    cutover_mode = "SHADOW_DUAL_WRITE"
    pg_auth = False
    try:
        from app.db.cutover.cutover_manager import cutover_manager
        cutover_mode = cutover_manager.current_mode.value
        pg_auth = cutover_manager.is_postgres_authoritative
    except Exception:
        pass

    resp = {
        "status": overall_status,
        "mongo": mongo_status,
        "redis": redis_status,
        "storage": "healthy",
        "queue": redis_status,
        "cutover_mode": cutover_mode,
        "postgres_authoritative": pg_auth
    }
    if pg_configured:
        resp["postgres"] = pg_status
    return resp

@app.get("/health/detailed")
async def detailed_health_check():
    from app.database.mongo import client
    from app.database.redis_client import redis_manager
    from app.db.postgres.session import is_postgres_healthy
    import firebase_admin
    import razorpay
    import os
    
    health = {"status": "ok", "services": {}}
    
    # Mongo
    try:
        await client.server_info()
        health["services"]["mongo"] = "healthy"
    except Exception as e:
        health["services"]["mongo"] = f"unhealthy ({str(e)})"
        health["status"] = "degraded"
        
    # PostgreSQL
    try:
        pg_configured = bool(os.getenv("DATABASE_URL") or os.getenv("POSTGRES_HOST"))
        if pg_configured:
            if await is_postgres_healthy():
                health["services"]["postgres"] = "healthy"
            else:
                health["services"]["postgres"] = "unhealthy"
                health["status"] = "degraded"
        else:
            health["services"]["postgres"] = "not_configured"
    except Exception as e:
        health["services"]["postgres"] = f"unhealthy ({str(e)})"
        health["status"] = "degraded"
        
    # Redis
    try:
        if await redis_manager.is_healthy():
            health["services"]["redis"] = "healthy"
        else:
            health["services"]["redis"] = "unhealthy"
            health["status"] = "degraded"
    except Exception as e:
        health["services"]["redis"] = f"unhealthy ({str(e)})"
        health["status"] = "degraded"
        
    # Firebase
    try:
        if firebase_admin._apps:
            health["services"]["firebase"] = "healthy"
        else:
            health["services"]["firebase"] = "uninitialized"
            health["status"] = "degraded"
    except Exception as e:
        health["services"]["firebase"] = f"unhealthy ({str(e)})"
        health["status"] = "degraded"
        
    # Razorpay
    try:
        key_id = os.getenv("RAZORPAY_KEY_ID")
        key_secret = os.getenv("RAZORPAY_KEY_SECRET")
        if key_id and key_secret:
            rzp = razorpay.Client(auth=(key_id, key_secret))
            health["services"]["razorpay"] = "healthy"
        else:
            health["services"]["razorpay"] = "unconfigured"
    except Exception as e:
        health["services"]["razorpay"] = f"unhealthy ({str(e)})"
        health["status"] = "degraded"
        
    # Zego
    health["services"]["zego"] = "healthy" if os.getenv("ZEGO_APP_ID") else "unconfigured"
    
    return health

@app.get("/liveness")
async def liveness_check():
    return {"status": "alive"}

@app.get("/readiness")
async def readiness_check():
    from app.database.mongo import client
    from app.db.postgres.session import is_postgres_healthy
    from fastapi.responses import JSONResponse
    
    errors = []
    # 1. MongoDB probe
    try:
        await client.server_info()
    except Exception as e:
        errors.append(f"mongo: {str(e)}")
        
    # 2. PostgreSQL probe (if configured in environment)
    if os.getenv("DATABASE_URL") or os.getenv("POSTGRES_HOST"):
        if not await is_postgres_healthy():
            errors.append("postgres: connection check failed")
            
    if errors:
        return JSONResponse(status_code=503, content={"status": "not ready", "errors": errors})
    return {"status": "ready"}


app.include_router(register_router)
app.include_router(login_router)
app.include_router(return_response)
app.include_router(psychiatrist_router)
app.include_router(assesment_router)
app.include_router(appointment_router)
app.include_router(appointment_request_router)
app.include_router(department_router)
app.include_router(patient_router)
app.include_router(payment_router)
app.include_router(counselor_router)
app.include_router(auth_router)
app.include_router(psychiatrist_earning)
app.include_router(counselor_earning)
app.include_router(room_router)
app.include_router(prescription_routes)
app.include_router(medicine_routes)
app.include_router(adminhistory)
app.include_router(admin_update_router)
app.include_router(user_routes)
app.include_router(status_routes)
app.include_router(call_meet_router)
app.include_router(video_call_history_router)
app.include_router(googlemeet_router)
app.include_router(reset_password_user)
app.include_router(psychiatrist_history_router)
app.include_router(counselor_history_router)
app.include_router(address_router)
app.include_router(psychiatrist_availability_router)
app.include_router(counselor_availability_router)
app.include_router(wallet_router)
app.include_router(google_router)
app.include_router(change_password_user)
app.include_router(self_talk_router)
app.include_router(professionals_router)
app.include_router(review_router)
app.include_router(consultation_rate_router)
app.include_router(todo_router)
app.include_router(fcm_router)
app.include_router(wellness_router)
app.include_router(chat_rest_router)
app.include_router(admin_analytics_router)
app.include_router(admin_operations_router)
app.include_router(admin_support_router)
app.include_router(admin_cms_router)
app.include_router(admin_broadcast_router)
app.include_router(admin_founder_ai_router)
app.include_router(admin_compliance_router)
app.include_router(admin_search_router)
app.include_router(admin_fraud_router)
app.include_router(admin_warehouse_router)
app.include_router(live_session_router)
app.include_router(queue_router)
app.include_router(settlement_router)
app.include_router(ceo_analytics_router)
app.include_router(commission_router)
app.include_router(wallet_hold_router)
app.include_router(expert_analytics_router)
app.include_router(pricing_router)
app.include_router(ai_recommendation_router)
app.include_router(ai_consultation_router)
app.include_router(creator_router)
app.include_router(enterprise_router)
app.include_router(global_search_router)
app.include_router(rbac_router)
app.include_router(api_platform_router)
app.include_router(workflow_router)
app.include_router(founder_os_router)
app.include_router(emotion_engine_router)
app.include_router(crisis_risk_engine_router)
app.include_router(ai_journal_router)
app.include_router(recovery_timeline_router)
app.include_router(ai_expert_matcher_router)
app.include_router(self_healing_router)
app.include_router(ai_life_memory_router)
app.include_router(digital_twin_router)
app.include_router(recovery_coach_router)
app.include_router(wellness_feed_router)
app.include_router(therapist_workspace_router)
app.include_router(family_mode_router)
app.include_router(emotion_music_router)
app.include_router(admin_control_router)

# Exception handlers
