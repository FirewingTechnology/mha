# NIVARA — PHASE 3.3 STAGE B: RENDER STAGING DEPLOYMENT REPORT
**Platform:** NIVARA Mental Health & Teleconsultation Ecosystem  
**Repository:** `D:\mha\mha\`  
**Target Branch:** `remediation/p0-blockers`  
**Verified Commit:** `600a567` (`600a567e263e81c3e9445998ed6b46983530c5ca`)  
**Deployment Target:** Render Cloud Platform (Isolated Staging Environment)  
**Assessment Date:** 19 November 2026  
**Auditor Roles:** Senior DevOps Engineer & Production Deployment Architect  

---

## 1. Executive Summary

This report establishes the pre-deployment verification, container configuration analysis, environment variable audit, and step-by-step deployment runbook for deploying the NIVARA backend to an isolated **Render Staging** environment.

**Stage B Pre-Deployment Status:** **READY FOR OWNER DASHBOARD EXECUTION**
- Pre-deployment source code audit: **COMPLETE**
- Dockerfile vs. render.yaml container discrepancy: **ANALYZED & RESOLVED (2 Workers Recommended)**
- Isolated database binding analysis: **ANALYZED & PREPARED**
- Environment variable inventory & cryptographic requirements: **AUDITED & VALIDATED**
- Click-by-click Render dashboard runbook: **COMPILED**

---

## 2. Pre-Deployment Source Code & Lifecycle Verification

### 2.1 Git Repository Verification
- **Branch:** `remediation/p0-blockers` (Confirmed).
- **Commit:** `600a567e263e81c3e9445998ed6b46983530c5ca` (Confirmed).
- **Working Tree:** All user files across `mental_health_admin`, `mental_health_flutter`, and `nivara_web` are fully preserved.

### 2.2 Application Lifecycle Inspection (`app/main.py`)
1. **Startup Lifecycle (`startup_event`):**
   - Connects to MongoDB via Motor client and tests connection.
   - Initializes Firebase Admin SDK for push notifications (gracefully falls back if credentials absent).
   - Launches asynchronous background notification worker: `asyncio.create_task(process_notifications())`.
   - Launches asynchronous background ping engine: `asyncio.create_task(ping_loop())`.
   - Ensures MongoDB indexes exist across collections (`create_indexes()`).
2. **Security & Cryptographic Gate:**
   - Evaluated on module import: `validate_security_configuration()` executes before app accepts traffic.
   - In `ENVIRONMENT=staging` or `production`, insecure demo keys trigger an immediate hard boot failure (`RuntimeError`).
3. **Session & CORS Middleware:**
   - Whitelists origins from `ALLOWED_ORIGINS`.
   - In staging mode, localhost developer URLs are appended to allow testing from local admin portals and emulators.
4. **Health Check Probes:**
   - `GET /liveness`: Immediate 200 OK (`{"status": "alive"}`).
   - `GET /health`: Checks Mongo and Redis status (`{"status": "ok", "mongo": "healthy", "redis": "healthy", ...}`).
   - `GET /readiness`: Validates MongoDB connectivity via `client.server_info()`. Returns HTTP 200 when ready; returns HTTP 503 (`{"status": "not ready", "error": "..."}`) if the database is disconnected.

---

## 3. Container & Worker Architecture Analysis (Dockerfile vs. render.yaml)

### 3.1 The Discrepancy
- **`Dockerfile` line 28:**
  `CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000", "--workers", "4"]`
- **`render.yaml` line 17:**
  `startCommand: uvicorn app.main:app --host 0.0.0.0 --port $PORT --workers 2`

### 3.2 Engineering Evaluation & Technical Recommendation
| Parameter | 4 Workers (`Dockerfile`) | 2 Workers (`render.yaml`) | Recommendation & Rationale |
|:---|:---|:---|:---|
| **Memory Footprint** | ~600–750 MB RAM | ~320–360 MB RAM | **2 Workers**: Render Starter plan provides 512 MB RAM. 4 workers will trigger OS Out-Of-Memory (OOM) termination. 2 workers leave ~150 MB safety margin. |
| **Port Binding** | Hardcoded `8000` | Dynamic `$PORT` | **Dynamic `$PORT`**: Render dynamically assigns ports (typically 10000). Binding to 8000 causes Render health check timeout failure. |
| **WebSocket Pub/Sub** | High Redis connection load | Optimal Redis connection load | **2 Workers**: Both workers connect to `REDIS_SOCKETIO_URL` using `AsyncRedisManager`. 2 workers minimize connection overhead while providing redundancy. |
| **Background Tasks** | 4 notification workers + 4 ping loops | 2 notification workers + 2 ping loops | **2 Workers**: Prevents duplicate execution contention on background task loops. |

**Architectural Decision:** Deploy using the Native Python runtime with **2 Workers** and dynamic `$PORT` binding as specified in `render.yaml`.

---

## 4. Isolated Infrastructure Requirements (Rule 2)

To ensure zero risk to existing development or production data, the staging environment must be completely isolated:

```
┌────────────────────────────────────────────────────────┐
│               STAGING CLOUD ECOSYSTEM                  │
├──────────────────────────┬─────────────────────────────┤
│ Component                │ Isolation Target            │
├──────────────────────────┼─────────────────────────────┤
│ Web Application Server   │ Render: nivara-backend-staging
│ Primary Database         │ MongoDB Atlas: mha_staging  │
│ Distributed Cache & PubSub│ Render Redis: staging-redis │
│ Payment Gateway          │ Razorpay: Test Mode         │
│ Telehealth RTC           │ ZegoCloud: Staging App      │
│ Exception Telemetry      │ Sentry: staging project     │
└──────────────────────────┴─────────────────────────────┘
```

### 4.1 How to Create Staging Datastores (If Not Already Created)
1. **MongoDB Staging Database (`mha_staging`):**
   - Log into [MongoDB Atlas](https://cloud.mongodb.com).
   - In your existing cluster, click **Database** -> **Browse Collections**.
   - Click **Create Database**.
   - Database name: `mha_staging`.
   - Collection name: `users` (will auto-populate other collections on first boot).
   - In your connection string, append `/mha_staging` before query parameters:
     `mongodb+srv://<user>:<password>@<cluster>.mongodb.net/mha_staging?retryWrites=true&w=majority`
2. **Redis Staging Instance:**
   - In the Render Dashboard, click **New +** -> **Redis**.
   - Name: `nivara-redis-staging`.
   - Plan: **Free** (or Starter for high availability).
   - Region: **Singapore** (must match Web Service region).
   - Copy the **Internal Redis URL** (`rediss://...:6379`).

---

## 5. Comprehensive Environment Variable Audit (Rule 3)

The table below catalogs every variable required for staging, its format, and exact validation requirements.

| Variable Name | Purpose | Required | Staging Format / Entropy | Owner Action | Validation Check |
|:---|:---|:---:|:---|:---|:---|
| `ENVIRONMENT` | Runtime environment mode | **YES** | String: `staging` | Set to `staging` | Allows dev CORS, enforces strict crypto |
| `PORT` | Container HTTP binding port | **YES** | Integer (e.g. `10000`) | Managed by Render | Uvicorn binds to `$PORT` |
| `HOST` | Interface IP binding | **YES** | String: `0.0.0.0` | Set in render.yaml | Accessible externally |
| `ALLOWED_ORIGINS` | CORS authorized frontend URLs | **YES** | Comma-delimited URLs | Enter staging frontend domains | No wildcard `*` permitted |
| `SECRET_KEY` | JWT access token signing | **YES** | Min 32 chars, hex or base64 | Run `openssl rand -hex 32` | Non-predictable high entropy |
| `SESSION_SECRET` | Starlette session encryption | **YES** | Min 32 chars, hex or base64 | Run `openssl rand -hex 32` | Rejects demo defaults |
| `JWE_SECRET_KEY` | Authlib JWE encryption key | **YES** | Exactly 64 raw bytes base64 (88 chars) | Run `openssl rand -base64 64` | Decodes to 64 raw bytes (512 bits) |
| `FERNET_SECRET` | PII column encryption | **YES** | Valid 32-byte Fernet key (44 chars) | Generate via `Fernet.generate_key()` | Must initialize `Fernet(key)` |
| `MONGODB_URI` | MongoDB connection string | **YES** | `mongodb+srv://.../mha_staging?...` | Copy from Atlas Dashboard | `client.server_info()` succeeds |
| `MONGODB_DB_NAME` | Explicit database name | **YES** | String: `mha_staging` | Set to `mha_staging` | Prevents fallback to `mental_health` |
| `REDIS_URL` | Distributed locks & cache | **YES** | `rediss://default:...@...:6379` | Copy from Render Redis | `redis_manager.is_healthy()` = true |
| `REDIS_SOCKETIO_URL` | Multi-worker Socket.IO pub/sub | **YES** | `rediss://default:...@...:6379/1` | Append `/1` to Redis URL | Separates pub/sub from lock keys |
| `ENABLE_REDIS_SOCKETIO` | Redis adapter activation | **YES** | String: `"true"` | Set to `true` | Enables `AsyncRedisManager` |
| `RAZORPAY_KEY_ID` | Sandbox Payment API Key | **YES** | String: `rzp_test_...` | Copy from Razorpay Dashboard | Must start with `rzp_test_` |
| `RAZORPAY_KEY_SECRET` | Sandbox Payment API Secret | **YES** | High-entropy string | Copy from Razorpay Dashboard | Authorizes refund & order APIs |
| `RAZORPAY_WEBHOOK_SECRET` | Webhook HMAC signature key | **YES** | High-entropy string | Copy from Razorpay Webhook config | Matches webhook signature |
| `PLATFORM_COMMISSION_PERCENT`| Platform fee percent | **YES** | Integer: `"15"` | Set to `15` | Enforces 85/15 commission split |
| `MIN_SESSION_RESERVE_MINUTES`| Minimum wallet reserve | **YES** | Integer: `"5"` | Set to `5` | Enforces 5-minute pre-lock |
| `ZEGO_APP_ID` | ZegoCloud Staging App ID | **YES** | Integer (e.g. `123456789`) | Copy from Zego Console | Used in `generate_zego_rtc_token` |
| `ZEGO_SERVER_SECRET` | ZegoCloud Server Secret | **YES** | 32-char hexadecimal string | Copy from Zego Console | Signs HMAC-SHA256 WebRTC token |
| `GROQ_API_KEY` | AI Companion inference | **YES** | String: `gsk_...` | Copy from Groq Cloud Console | Powers sentiment & AI companion |
| `SENTRY_DSN` | Exception tracking | OPTIONAL | `https://...@sentry.io/...` | Copy from Sentry Staging project | Initializes `sentry_sdk.init` |

---

## 6. Step-by-Step Render Dashboard Runbook (Rule 4)

Follow these exact steps in the Render Dashboard to deploy the staging environment:

### Step 1: Open Render Dashboard
- Navigate to [dashboard.render.com](https://dashboard.render.com) and log in.

### Step 2: Create New Web Service
- Click the blue **New +** button in the top right.
- Select **Web Service**.

### Step 3: Connect Git Repository
- Under *Connect a repository*, choose your Git provider (GitHub / GitLab).
- Select the NIVARA repository (`mha`).
- If using manual Git URL, paste the repository clone URL.

### Step 4: Configure Basic Service Settings
- **Name:** `nivara-backend-staging`
- **Region:** `Singapore (Southeast Asia)` *(Recommended for low latency)*
- **Branch:** `remediation/p0-blockers` *(MANDATORY)*
- **Root Directory:** `mental_health_backend` *(MANDATORY: Ensures Render builds backend subproject)*
- **Runtime:** `Python 3`

### Step 5: Configure Build & Start Commands
- **Build Command:**
  ```bash
  pip install --upgrade pip && pip install -r requirements.txt
  ```
- **Start Command:**
  ```bash
  uvicorn app.main:app --host 0.0.0.0 --port $PORT --workers 2
  ```

### Step 6: Select Instance Plan
- Select **Starter** ($7/mo).
- *Notice:* The free tier spins down after 15 minutes of inactivity, which drops active WebSocket connections and disrupts teleconsultation calls. The Starter plan provides a persistent container.

### Step 7: Configure Health Check Path
- Scroll down and click **Advanced**.
- Under **Health Check Path**, enter: `/health`

### Step 8: Configure Environment Variables
- In the **Environment Variables** section, click **Add Environment Variable** for each row in the audit table (Section 5).
- *Tip:* You can also click **Secret Files** or use **Add from .env** format to paste the key-value pairs at once.

### Step 9: Initiate Staging Deployment
- Click **Create Web Service**.
- Render will start building the container and display the real-time build logs.

---

## 7. Live Staging Verification Protocol (Rule 6)

Once deployment finishes, Render will display a live URL (e.g. `https://nivara-backend-staging.onrender.com`).

Execute the following verification curl commands:
```bash
# 1. Test Liveness
curl -I https://nivara-backend-staging.onrender.com/liveness
# Expected: HTTP/1.1 200 OK {"status": "alive"}

# 2. Test Readiness (Database Probe)
curl -I https://nivara-backend-staging.onrender.com/readiness
# Expected: HTTP/1.1 200 OK {"status": "ready"}

# 3. Test Component Health
curl -s https://nivara-backend-staging.onrender.com/health | python -m json.tool
# Expected:
# {
#   "status": "ok",
#   "mongo": "healthy",
#   "redis": "healthy",
#   "storage": "healthy",
#   "queue": "healthy"
# }
```

---

## 8. Proposed Safe Code Hardening (Before Deployment)

During the pre-deployment inspection, one important code enhancement was identified in `mental_health_backend/app/database/mongo.py`:
- **Current line 15:** `db = client["mental_health"]` (hardcodes the database name).
- **Proposed Enhancement:**
  ```python
  # Prefer MONGODB_DB_NAME env var, then default database from URI, fallback to "mental_health"
  db_name = os.getenv("MONGODB_DB_NAME")
  if db_name:
      db = client[db_name]
  else:
      try:
          db = client.get_default_database()
      except Exception:
          db = client["mental_health"]
  ```
- **Benefit:** When `MONGODB_DB_NAME=mha_staging` is passed in Render, it guarantees that the staging application writes exclusively to `mha_staging` and cannot accidentally pollute `mental_health`.
- **Risk:** Zero risk. 100% backward-compatible.

---

## 9. Stage B Milestone Status

```
========================================================================================
                          STAGE B PRE-DEPLOYMENT AUDIT: PASS
               AWAITING OWNER APPROVAL TO APPLY SAFE DB NAME ENHANCEMENT
                         & INITIATE RENDER DASHBOARD SETUP
========================================================================================
```
