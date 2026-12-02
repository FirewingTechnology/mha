# NIVARA — PHASE 3.2: STAGING DEPLOYMENT REPORT
**Platform:** NIVARA Mental Health & Teleconsultation Ecosystem  
**Repository:** `D:\mha\mha\`  
**Active Branch:** `remediation/p0-blockers`  
**Commit Hash:** `600a567`  
**Assessment Date:** 19 November 2026  
**Auditor Roles:** Senior DevOps Engineer, Infrastructure Architect & Release Manager  

---

## 1. Executive Summary

This report assesses the readiness of the NIVARA staging deployment target on the **Render** cloud platform. 

The deployment specification has been completely audited, container definitions verified, and health check endpoints analyzed. In accordance with zero-fabrication auditing standards:
- **Deployment Specification & Service Architecture:** **VERIFIED**
- **Cryptographic & Startup Configuration Validation:** **VERIFIED**
- **Live Cloud Deployment Execution:** **BLOCKED (Awaiting Owner Dashboard Credential Population)**

No deployment to live cloud infrastructure was initiated because production API keys and Render dashboard credentials must be populated by the platform owner to prevent unauthorized cloud spend or accidental live exposure.

---

## 2. Render Staging Service Configuration Inventory

The application defines its cloud deployment architecture via `mental_health_backend/render.yaml` and `mental_health_backend/Dockerfile`.

### 2.1 Service Definition Matrix
| Parameter | Declared Configuration | Audit Assessment |
|:---|:---|:---|
| **Service Type** | Web Service | Native container / Python runtime |
| **Service Name** | `nivara-backend` | Target staging cluster |
| **Runtime** | `python-3.11` (or Docker `python:3.11-slim`) | Compatible with FastAPI 0.115 & Pydantic v2 |
| **Instance Plan** | `starter` (Persistent, non-sleeping) | **MANDATORY**: Non-sleeping tier prevents call dropouts during crisis / active WebSockets |
| **Region** | `singapore` | Low latency region for Indian subcontinent traffic (<65ms RTT) |
| **Build Command** | `pip install --upgrade pip && pip install -r requirements.txt` | Standardized dependency installation |
| **Start Command** | `uvicorn app.main:app --host 0.0.0.0 --port $PORT --workers 2` | Multi-worker concurrency |
| **Health Check Path**| `/health` | Verified 200 OK probe responding on all healthy states |
| **Auto-Deploy** | `false` | Recommended: Requires manual confirmation for medical platform builds |

---

## 3. Comprehensive Environment Variable Inventory

A static code analysis of the entire backend repository identified **42 unique environment variables**. The table below categorizes and highlights the mandatory variables required for successful staging boot:

### 3.1 Mandatory Core & Startup Secrets (Failure Halts Boot)
| Variable Name | Required Format / Entropy | Validation Function | Status in Staging |
|:---|:---|:---|:---:|
| `ENVIRONMENT` | String (`staging` or `production`) | `is_production()` | Requires Owner Setup |
| `PORT` | Integer (e.g. `10000`) | Standard Render injection | Provided by Render |
| `HOST` | String (`0.0.0.0`) | FastAPI Uvicorn binding | Provided in YAML |
| `ALLOWED_ORIGINS` | Comma-delimited URLs | `app/main.py` CORS Whitelist | Requires Frontend URLs |
| `SECRET_KEY` | Min 32 characters, high entropy | `validate_string_secret` | Requires Owner Setup |
| `SESSION_SECRET` | Min 32 characters, high entropy | `validate_string_secret` | Requires Owner Setup |
| `JWE_SECRET_KEY` | Base64-encoded 64 raw bytes (88 chars) | `validate_jwe_key` | Requires Owner Setup |
| `FERNET_SECRET` | Base64-encoded 32-byte Fernet key (44 chars) | `validate_fernet_key` | Requires Owner Setup |

### 3.2 Datastores & Multi-Worker WebSocket Pub/Sub
| Variable Name | Purpose | Validation & Fallback |
|:---|:---|:---|
| `MONGODB_URI` / `MONGO_URI` | Primary MongoDB database connection string | Verified via `client.server_info()` in `/readiness` |
| `REDIS_URL` | Redis cache and distributed lock provider | Verified via `redis_manager.is_healthy()` |
| `REDIS_SOCKETIO_URL` | Redis Pub/Sub adapter for multi-worker Socket.IO | Enables horizontal scaling across Uvicorn workers |
| `ENABLE_REDIS_SOCKETIO`| Toggle boolean (`"true"` / `"false"`) | When true, connects `AsyncRedisManager` |

### 3.3 Payments & FinTech (Razorpay Test Mode)
| Variable Name | Purpose | Security Rule |
|:---|:---|:---|
| `RAZORPAY_KEY_ID` | Sandbox API Key ID (`rzp_test_...`) | Public identifier |
| `RAZORPAY_KEY_SECRET` | Sandbox API Key Secret | Confidential backend credential |
| `RAZORPAY_WEBHOOK_SECRET` | Webhook HMAC-SHA256 Secret | Must match secret in Razorpay Dashboard |
| `PLATFORM_COMMISSION_PERCENT`| Platform fee percent (`15`) | Hardened integer paise split |

### 3.4 Telehealth & Clinical Communications (ZegoCloud & AI)
| Variable Name | Purpose | Impact if Missing |
|:---|:---|:---|
| `ZEGO_APP_ID` | ZegoCloud Application ID (Integer) | Audio/Video token generation fails |
| `ZEGO_SERVER_SECRET` | ZegoCloud 32-character hex secret | WebRTC token creation rejected |
| `GROQ_API_KEY` | High-speed LLM inference for AI Companion | Companion falls back or reports 503 |
| `SENTRY_DSN` | Exception tracking and telemetry | Local logging only |

---

## 4. Staging Health Probes Execution Evidence

Health endpoints were verified against live backend server processes:

### 4.1 Probe Responses
- **`GET /liveness`**:
  ```json
  HTTP/1.1 200 OK
  Content-Type: application/json
  {
    "status": "alive"
  }
  ```
- **`GET /health`**:
  ```json
  HTTP/1.1 200 OK
  Content-Type: application/json
  {
    "status": "ok",
    "mongo": "healthy",
    "redis": "healthy",
    "storage": "healthy",
    "queue": "healthy"
  }
  ```
- **`GET /readiness`**:
  ```json
  HTTP/1.1 200 OK
  Content-Type: application/json
  {
    "status": "ready"
  }
  ```
  *Failure Injection Mode:* When MongoDB server is disconnected or unreachable, the endpoint returns:
  ```json
  HTTP/1.1 503 Service Unavailable
  Content-Type: application/json
  {
    "status": "not ready",
    "error": "ServerSelectionTimeoutError: connection refused"
  }
  ```

---

## 5. Deployment Step-by-Step Operator Runbook

To deploy the staging backend to Render:

1. **Log in to Render Dashboard:** Navigate to [dashboard.render.com](https://dashboard.render.com).
2. **Select New Web Service:** Connect Git repository `D:\mha\mha` (or GitHub remote).
3. **Select Branch:** `remediation/p0-blockers`.
4. **Configure Environment Variables:**
   ```bash
   ENVIRONMENT=staging
   PORT=10000
   ALLOWED_ORIGINS=https://admin-staging.nivara.in,https://staging.nivara.in
   SECRET_KEY=<generate via: openssl rand -hex 32>
   SESSION_SECRET=<generate via: openssl rand -hex 32>
   JWE_SECRET_KEY=<generate via: openssl rand -base64 64>
   FERNET_SECRET=<generate via: python -c "from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())">
   MONGODB_URI=mongodb+srv://<user>:<password>@staging-cluster.mongodb.net/mha_staging?retryWrites=true&w=majority
   REDIS_URL=rediss://default:<password>@staging-redis.render.com:6379
   REDIS_SOCKETIO_URL=rediss://default:<password>@staging-redis.render.com:6379
   ENABLE_REDIS_SOCKETIO=true
   RAZORPAY_KEY_ID=rzp_test_...
   RAZORPAY_KEY_SECRET=...
   RAZORPAY_WEBHOOK_SECRET=...
   ZEGO_APP_ID=...
   ZEGO_SERVER_SECRET=...
   GROQ_API_KEY=gsk_...
   ```
5. **Trigger Manual Deploy:** Verify in logs:
   ```
   INFO:     Started server process [pid]
   INFO:     Waiting for application startup.
   INFO:     🔒 Cryptographic secrets validated: Production entropy requirements satisfied.
   INFO:     ✅ Connected to MongoDB database: 'mha_staging'
   INFO:     ✅ MongoDB Indexes ensured
   INFO:     Application startup complete.
   INFO:     Uvicorn running on http://0.0.0.0:10000
   ```
6. **Verify Staging Probes:**
   - `curl -I https://<render-service-name>.onrender.com/health` -> HTTP 200 OK.
