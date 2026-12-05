# PHASE 11.6 — BACKEND DEPLOYMENT READINESS

## 1. ASGI & Startup Configuration (`mental_health_backend/`)
- **Entrypoint**: `app.main:app` (`FastAPI` v2.7.0, `uvicorn==0.35.0`).
- **Middleware Stack**: `TenantMiddleware`, `slowapi==0.1.9` rate limiter, `logging_middleware`, `SessionMiddleware` (enforces `validate_string_secret` >= 32 chars in production), and `CORSMiddleware` (whitelists `ALLOWED_ORIGINS`; disables dev localhost regex when `ENVIRONMENT=production`).
- **Socket.IO**: Mounted at `/socket.io` (`socket_app` via `python-socketio==5.13.0`), initialized with `register_socket_startup(app)`.
- **Health Endpoints**: `/`, `/health`, `/health/detailed`, `/liveness`, `/readiness` (probes MongoDB `client.server_info()` and PostgreSQL if configured).

## 2. Key Dependencies (`requirements.txt`)
- `fastapi==0.116.1`, `uvicorn==0.35.0`, `motor==3.5.1`, `pymongo==4.8.0`, `redis>=5.0.0`, `python-socketio==5.13.0`, `cryptography==45.0.6`, `razorpay>=1.4.1`, `slowapi==0.1.9`, `sentry-sdk==1.45.0`.

## 3. Staging Readiness Observations
- **Swagger/OpenAPI Docs**: `app/main.py:127` leaves `/docs`, `/redoc`, and `/openapi.json` enabled by default (`docs_url` not gated on `ENVIRONMENT != "production"`). Acceptable for staging behind IP/auth or Nginx restriction; recommended to disable for production.
- **Verified Tests**: `154 passed, 4 skipped` (`LIVE_POSTGRES_URL` absent locally).
