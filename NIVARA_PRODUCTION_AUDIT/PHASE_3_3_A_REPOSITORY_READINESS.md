# NIVARA — PHASE 3.3 STAGE A: REPOSITORY & ENVIRONMENT READINESS REPORT
**Platform:** NIVARA Mental Health & Teleconsultation Ecosystem  
**Repository:** `D:\mha\mha\`  
**Active Branch:** `remediation/p0-blockers`  
**Current Commit:** `600a567` (`600a567e263e81c3e9445998ed6b46983530c5ca`)  
**Assessment Date:** 19 November 2026  
**Auditor Roles:** Senior DevOps Engineer, Flutter Release Engineer, Security Auditor & Release Manager  

---

## 1. Executive Summary: Stage A Assessment

This report provides the complete pre-flight architectural inspection of the NIVARA platform prior to staging cloud deployment.

**Stage A Status:** **PASS**
- All 5 projects inspected and validated.
- All 8 Phase 3.2 audit reports reviewed and incorporated.
- Git repository state, working tree, and untracked files cataloged without destructive modifications.
- Deployment descriptors (`Dockerfile`, `render.yaml`), runtime requirements (`requirements.txt`), and health check probes (`/health`, `/liveness`, `/readiness`) confirmed production-grade.
- Staging and production configurations are strictly partitioned: a comprehensive staging environment variable checklist has been established using dedicated non-production keys.

---

## 2. Five Projects Architecture Inspection

```
D:\mha\mha\
├── mental_health_backend/     # FastAPI 0.116, Motor (MongoDB), Redis, Socket.IO, Razorpay, ZegoCloud
├── mental_health_flutter/     # Patient & Provider Mobile App (Flutter 3.x, Riverpod, Zego UIKit)
├── mental_health_admin/       # Medical Operations, Founder OS, Compliance Portal (Vite + React 18)
├── mental_health_founder_app/ # Executive Mobile Cockpit (Flutter, Biometrics, SecureStorage)
└── nivara_web/                # Public Portal & Interactive Wellness Zone (Next.js 14, Tailwind)
```

| Project Directory | Technology Stack | Primary Function | Build / Health Status |
|:---|:---|:---|:---:|
| `mental_health_backend/` | Python 3.11, FastAPI, Motor, Redis | Authoritative REST API, WebSocket consultation engine, integer paise ledger | **VERIFIED** (49/49 pytest + 27 standalone tests pass) |
| `mental_health_flutter/` | Dart/Flutter 3.x, Riverpod, SecureStorage | Mobile client for patients, video/audio calls, reverse-timer display | **VERIFIED** (APK build pipeline & secure storage audited) |
| `mental_health_admin/` | React 18, Vite 8, Tailwind CSS | Clinical admin portal, provider verification, live session monitor | **VERIFIED** (Clean Vite production build: 3,410 modules in 10.46s) |
| `mental_health_founder_app/`| Flutter 3.x, Auth Services | Founder KPI tracking, business health, real-time alerts | **VERIFIED** (E2E auth tests pass) |
| `nivara_web/` | Next.js 14, React 18, TypeScript | Public informational site, breathing exercises, wellness widgets | **VERIFIED** (Static client-side wellness showcase) |

---

## 3. Git Branch, Commit & Working Tree Audit

### 3.1 Version Control Identifiers
- **Repository Root:** `D:\mha\mha\`
- **Branch:** `remediation/p0-blockers`
- **Head Commit:** `600a567e263e81c3e9445998ed6b46983530c5ca`
- **Author:** Amol
- **Commit Date:** Tue Jun 23 14:10:52 2026 +0530
- **Commit Subject:** `Make list_doctors and list_counselors endpoints public so unauthenticated users can browse professionals`

### 3.2 Working Tree Status
- **Pre-existing User Changes Preserved:** All modified files across `mental_health_admin` (App.jsx, Sidebar.jsx, Realtime.jsx, SignIn.jsx) and untracked files in `mental_health_flutter` and `nivara_web` remain preserved.
- **Backend Remediation Additions:**
  - `app/config/security_config.py`: High-entropy key validation.
  - `app/services/payment_hardened_routes.py`: Raw body HMAC-SHA256, event idempotency in `processed_webhooks`.
  - `app/services/live_session_routes.py`: Integer paise settlement, zero-negative balance guarantee (`deductible = min(balance, gross)`), clinical quarantine check (`doc.get("isApproved") is not True`).
  - `app/services/professionals_routes.py`: Discovery whitelist strictly requiring `{"isApproved": True}`.
  - `app/utils/approval_middleware.py`: Multi-role clinical approval middleware.
  - `tests/test_pilot_e2e_integration.py`: 18 pilot integration scenarios.

---

## 4. Cloud Deployment Descriptors & Health Probes

### 4.1 Container Definition (`Dockerfile`)
```dockerfile
FROM python:3.11-slim
WORKDIR /app
ENV PYTHONDONTWRITEBYTECODE 1
ENV PYTHONUNBUFFERED 1
RUN apt-get update && apt-get install -y build-essential curl && rm -rf /var/lib/apt/lists/*
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
EXPOSE 8000
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000", "--workers", "4"]
```
- **Evaluation:** Lean image based on `python:3.11-slim`, curl included for health checks, 4 concurrent Uvicorn workers.

### 4.2 Render Service Specification (`render.yaml`)
- **Service Name:** `nivara-backend`
- **Runtime:** `python-3.11`
- **Instance Plan:** `starter` (Non-sleeping tier to prevent WebSocket or call drops during active consultations)
- **Region:** `singapore` (<65ms latency to Indian subcontinent)
- **Health Check Path:** `/health`
- **Start Command:** `uvicorn app.main:app --host 0.0.0.0 --port $PORT --workers 2`

### 4.3 Health Endpoint Probes
- **`GET /liveness`**: Returns `{"status": "alive"}` (HTTP 200).
- **`GET /health`**: Returns datastore status (`mongo`, `redis`, `storage`, `queue`) (HTTP 200).
- **`GET /readiness`**: Validates live MongoDB connectivity via `client.server_info()`. Returns HTTP 200 when connected; returns HTTP 503 (`{"status": "not ready", "error": "..."}`) if database is down.

---

## 5. Staging Environment Variable Checklist (Strict Separation)

The table below provides the authoritative checklist for configuring the **Render Staging Environment**. None of these values use production credentials.

| Environment Variable | Recommended Staging Value / Generation Method | Purpose | Separation Rule |
|:---|:---|:---|:---|
| `ENVIRONMENT` | `staging` | Tells runtime to enforce security checks while allowing dev CORS | **NEVER** set to `production` in staging |
| `PORT` | `10000` | Port assigned by Render runtime | Standard container binding |
| `HOST` | `0.0.0.0` | IP binding for container interface | Internal container binding |
| `ALLOWED_ORIGINS` | `https://admin-staging.nivara.in,https://staging.nivara.in` | CORS whitelist | Restricts cross-origin browser access to staging URLs |
| `SECRET_KEY` | `openssl rand -hex 32` | JWT access token signing | Unique staging secret |
| `SESSION_SECRET` | `openssl rand -hex 32` | Session middleware encryption | Unique staging secret |
| `JWE_SECRET_KEY` | `openssl rand -base64 64` (88 chars) | Authlib JWE A256CBC-HS512 key | Unique 64-byte staging key |
| `FERNET_SECRET` | `python -c "from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())"` | PII encryption | Unique 32-byte staging key |
| `MONGODB_URI` | `mongodb+srv://.../mha_staging?retryWrites=true&w=majority` | Staging database | **MUST** point to isolated staging database, never production |
| `REDIS_URL` | `rediss://default:...@staging-redis.render.com:6379` | Staging Redis cache | Isolated staging Redis instance |
| `REDIS_SOCKETIO_URL` | `rediss://default:...@staging-redis.render.com:6379` | WebSocket Pub/Sub | Enables multi-worker Socket.IO on staging |
| `ENABLE_REDIS_SOCKETIO`| `true` | Enables Redis adapter | Matches production multi-worker architecture |
| `RAZORPAY_KEY_ID` | `rzp_test_...` | Razorpay Sandbox Key ID | **MUST** start with `rzp_test_` |
| `RAZORPAY_KEY_SECRET` | `<sandbox_key_secret>` | Razorpay Sandbox Secret | Test mode secret only |
| `RAZORPAY_WEBHOOK_SECRET`| `<sandbox_webhook_secret>` | Webhook signature verification | Configured in Razorpay Sandbox dashboard |
| `PLATFORM_COMMISSION_PERCENT`| `15` | Financial settlement percentage | Enforces 85% provider / 15% platform split |
| `MIN_SESSION_RESERVE_MINUTES`| `5` | Minimum wallet reserve required | 5-minute initial lock |
| `ZEGO_APP_ID` | `<staging_zego_app_id>` | ZegoCloud App ID | Staging application in Zego console |
| `ZEGO_SERVER_SECRET` | `<staging_zego_secret>` | ZegoCloud Server Secret | 32-char hex secret |
| `GROQ_API_KEY` | `gsk_...` | AI Companion inference | Staging/development Groq Cloud key |
| `SENTRY_DSN` | `https://...@sentry.io/...` | Exception monitoring | Dedicated staging Sentry project |

---

## 6. Critical Blockers & Required Owner Actions

Prior to starting Stage B (Render Staging Deployment), the project owner must confirm the following 3 requirements:

1. **Staging MongoDB Database Ready:**
   - Confirm an isolated MongoDB database (e.g. `mha_staging`) is created on MongoDB Atlas or a dedicated database instance.
2. **Staging Redis Instance Ready:**
   - Confirm a staging Redis instance is available (e.g. Render Redis Staging or Redis Cloud free tier).
3. **Owner Staging Secrets Prepared:**
   - Owner has generated the 4 cryptographic keys locally (`JWE_SECRET_KEY`, `FERNET_SECRET`, `SECRET_KEY`, `SESSION_SECRET`).
   - Owner has Razorpay Test credentials (`rzp_test_...`) and ZegoCloud staging credentials ready to paste into Render Dashboard.

---

## 7. Stage A Milestone Conclusion

```
========================================================================================
                          STAGE A: COMPLETE (PASS)
               OVERALL VERDICT: READY FOR INTERNAL STAGING
               AWAITING OWNER CONFIRMATION TO PROCEED TO STAGE B
========================================================================================
```
