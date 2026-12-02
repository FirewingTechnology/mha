# NIVARA — PRODUCTION-LIKE STAGING & OPERATIONS RUNBOOK
**Document Version:** 1.0.0  
**Audit Date:** November 19, 2026  
**Auditor Roles:** Senior DevOps Engineer, Cloud Infrastructure Architect, SRE  
**Branch:** `remediation/p0-blockers`  
**Repository Root:** `D:\mha\mha\`  
**Target Hosting:** Render Web Service, MongoDB Atlas, Upstash Redis  

---

## 1. PURPOSE & STAGING PRINCIPLES

This runbook specifies the configuration, operational topology, multi-instance scalability, database backup/restore procedures, health monitoring, and rollback strategies required to operate NIVARA in a staging and controlled pilot environment.

### Staging Rules:
- **Zero Cloud Impact**: Staging validation must be performed in isolated environments without incurring unexpected costs.
- **Credential Hygiene**: Production secrets are never hardcoded in git; they reside exclusively in Render environment variables.
- **Fail-Safe Design**: Health probes immediately reflect underlying database dependencies (`/readiness` returns 503 if MongoDB disconnects).

---

## 2. INFRASTRUCTURE & TOPOLOGY SPECIFICATION

```
                           [ Cloudflare / Render CDN (HTTPS / WSS) ]
                                              │
                      ┌───────────────────────┴───────────────────────┐
                      ▼                                               ▼
          [ Backend Web Instance 1 ]                     [ Backend Web Instance 2 ]
          (FastAPI / Uvicorn Workers)                    (FastAPI / Uvicorn Workers)
                      │                                               │
                      ├───────────────────────┬───────────────────────┤
                      ▼                       ▼                       ▼
            [ MongoDB Atlas M10+ ]   [ Upstash Redis Pub/Sub ]   [ Groq AI Cloud ]
            (Primary / Secondary)    (Session Locks, Sockets)    (LLM Inference)
```

---

## 3. CONFIGURATION INVENTORY & ENVIRONMENT VARIABLES

All variables must be populated in the **Render Web Service Settings** -> **Environment**:

| Variable | Recommended Pilot Value | Purpose |
|---|---|---|
| `ENVIRONMENT` | `staging` (or `production`) | Triggers strict key validation and production security defaults. |
| `ALLOWED_ORIGINS` | `https://admin.nivara.in,https://nivara.in` | Strict CORS whitelist for browser clients. |
| `MONGODB_URL` | `mongodb+srv://<user>:<pwd>@cluster0.mongodb.net/` | Primary MongoDB Atlas connection string. |
| `DATABASE_NAME` | `mental_health_db` | Main application database name. |
| `REDIS_URL` | `rediss://default:<pwd>@<host>.upstash.io:6379` | Distributed locks, rate limiting, and alert counters. |
| `ENABLE_REDIS_SOCKETIO` | `true` | Enables Redis pub/sub adapter for multi-instance Socket.IO scaling. |
| `SECRET_KEY` | *(64-char Hex)* | General HS256 JWT signature secret. |
| `SESSION_SECRET` | *(64-char Hex)* | Starlette session cookie encryption secret. |
| `JWE_SECRET_KEY` | *(88-char Base64)* | RFC 7518 A256CBC-HS512 64 raw byte key. |
| `FERNET_SECRET` | *(44-char Base64)* | Symmetric encryption for session refresh tokens at rest. |
| `RAZORPAY_KEY_ID` | `rzp_test_...` / `rzp_live_...` | Razorpay API Key ID. |
| `RAZORPAY_KEY_SECRET` | *(32-char String)* | Razorpay API Secret for order creation & callback verification. |
| `RAZORPAY_WEBHOOK_SECRET` | *(32-char String)* | Webhook raw body HMAC-SHA256 signature secret. |
| `ZEGO_APP_ID` | *(Integer App ID)* | ZegoCloud Application ID. |
| `ZEGO_SERVER_SECRET` | *(32-char Hex)* | ZegoCloud ServerSecret for RTC token minting. |
| `GROQ_API_KEY` | `gsk_...` | Groq Cloud AI API key. |
| `PLATFORM_COMMISSION_PERCENT`| `15` | Authoritative platform revenue split (15%). |

---

## 4. HEALTH CHECK & READINESS SPECIFICATION

### 4.1. Liveness Probe
- **Endpoint**: `GET /liveness`
- **Port**: `8000` (Render default HTTP port)
- **Expected Status**: HTTP 200 `{"status": "alive"}`
- **Purpose**: Verifies Uvicorn server event loop is responsive.

### 4.2. Readiness Probe
- **Endpoint**: `GET /readiness`
- **Expected Status**: 
  - **HTTP 200** `{"status": "ready", "database": "connected"}` when MongoDB ping succeeds.
  - **HTTP 503** `Service Unavailable` `{"status": "not ready", "database": "disconnected"}` when database ping fails.
- **Purpose**: Prevents Render traffic balancer from routing user requests to instances before database connections are established.

---

## 5. DATABASE BACKUP, RESTORE & DISASTER RECOVERY

### 5.1. Automated Daily Snapshots (MongoDB Atlas)
- **Retention**: Continuous Cloud Backups with 7-day point-in-time recovery (PITR).
- **Snapshot Frequency**: Automated hourly snapshots with daily archival.

### 5.2. On-Demand Pre-Deployment Dump Procedure
Before deploying major database changes or key migrations:
```bash
mongodump --uri="$MONGODB_URL" --db=mental_health_db --gzip --archive=backup_pre_deploy_$(date +%Y%m%d_%H%M%S).gz
```

### 5.3. Point-in-Time Restore Procedure
If data corruption or fatal schema regression occurs:
```bash
mongorestore --uri="$MONGODB_URL" --drop --gzip --archive=backup_pre_deploy_YYYYMMDD_HHMMSS.gz
```

---

## 6. DEPLOYMENT & ROLLBACK PROCEDURES

### 6.1. Deployment Workflow (Render Rolling Deployment)
1. Commit code to `main` branch.
2. Render detects webhook trigger and initiates Docker build via [Dockerfile](file:///D:/mha/mha/mental_health_backend/Dockerfile).
3. New container boots; `/liveness` and `/readiness` probes are polled.
4. Once `/readiness` returns 200, traffic switches to the new container.
5. Old container receives `SIGTERM`, finishes active requests (30s grace period), and shuts down.

### 6.2. Instant Rollback Procedure
If unexpected errors occur post-deploy:
1. Open **Render Dashboard** -> Navigate to `mental-health-backend`.
2. Go to **Deploys** tab.
3. Locate the previous stable deploy.
4. Click **Rollback to this deploy**.
5. Render immediately spins up the prior container image within 60 seconds.
