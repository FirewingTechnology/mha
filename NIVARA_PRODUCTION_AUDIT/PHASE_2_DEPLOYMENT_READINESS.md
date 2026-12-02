# Phase 2 — Production Cloud Deployment Readiness Assessment

**Platform**: NIVARA Backend (`mental_health_backend/`)  
**Auditor**: Independent Principal DevSecOps Architect  
**Date**: November 2026  
**Status**: Ready for Owner Review & Manual Approval  

---

## 1. Current Infrastructure Defect & Problem Statement

The initial backend deployment configuration specified Render's free tier (`plan: free` in `render.yaml`).

### Operational Consequences of Free-Tier Compute in Healthcare:
1. **Sleep-Mode Inactivity**:
   Render's free tier spins down service containers after 15 minutes of inactivity.
2. **50–90s Cold Start Delay**:
   Waking a sleeping container requires 50–90 seconds. If a patient experiencing an acute suicidal crisis attempts to connect to the crisis engine or self-talk companion, the connection will time out.
3. **WebSockets Severance**:
   When free-tier containers restart or cycle, all active Socket.IO connections, WebSockets, and in-call signaling sessions are terminated immediately.
4. **Conclusion**:
   **Free-tier sleeping compute is clinically unsafe and operationally incompatible with real-time teleconsultations.**

---

## 2. Recommended Production Hosting Architecture

To support a controlled pilot (up to 200 patients and 20 licensed clinicians) with 99.9% availability, the platform requires persistent, continuous compute with zero sleep behavior.

### 2.1. Compute Tier (Continuous Container)
- **Primary Platform Options**:
  - **Option A (Render)**: Render Web Service on `Starter` ($7/mo) or `Standard` ($25/mo) tier. 1–2 CPU cores, 1–2 GB RAM.
  - **Option B (AWS ECS Fargate / DigitalOcean App Platform)**: 1 vCPU, 2 GB RAM container task with Application Load Balancer.
- **Worker Configuration**:
  - `uvicorn app.main:app --host 0.0.0.0 --port $PORT --workers 2`
  - 2 workers per container provides concurrent request processing without thread contention on async Motor/Redis drivers.

### 2.2. Managed Datastores
- **MongoDB**:
  - **MongoDB Atlas** M10 dedicated cluster (or M2/M5 shared cluster for early pilot).
  - WiredTiger storage engine, TLS 1.3 encryption in transit, disk encryption at rest.
  - Continuous automated daily backups with point-in-time recovery.
- **Redis Cache & Coordination**:
  - **Redis Cloud** / **Upstash** / **Render Redis** ($7–$15/mo).
  - DB 0: Distributed wallet locks, rate-limiting counters, and session heartbeats.
  - DB 1: Socket.IO `AsyncRedisManager` pub/sub adapter.

---

## 3. Mandatory Environment Variables Checklist

Before initiating production deployment, the platform owner must configure the following environment variables in the cloud provider's dashboard:

| Variable Name | Description & Requirement | Sensitivity |
| :--- | :--- | :--- |
| `ENVIRONMENT` | Must be set to `production` | Public |
| `MONGODB_URI` | Atlas connection string (`mongodb+srv://...`) | Secret |
| `REDIS_URL` | Redis URI for DB 0 (e.g. `rediss://default:pwd@host:port/0`) | Secret |
| `REDIS_SOCKETIO_URL` | Redis URI for DB 1 (e.g. `rediss://default:pwd@host:port/1`) | Secret |
| `SECRET_KEY` | 32+ char hex key for JWT token signatures (`openssl rand -hex 32`) | Secret |
| `SESSION_SECRET` | 32+ char hex key for Starlette session cookies (`openssl rand -hex 32`) | Secret |
| `JWE_SECRET_KEY` | 64-byte base64 key for JWE encryption (`openssl rand -base64 64`) | Secret |
| `FERNET_SECRET` | 32-byte Fernet key (`Fernet.generate_key()`) | Secret |
| `ALLOWED_ORIGINS` | Comma-separated domains (`https://admin.nivara.in,https://nivara.in`) | Config |
| `RAZORPAY_KEY_ID` | Production Razorpay Key ID (`rzp_live_...`) | Config |
| `RAZORPAY_KEY_SECRET` | Production Razorpay Key Secret | Secret |
| `RAZORPAY_WEBHOOK_SECRET`| Production Razorpay Webhook Secret | Secret |
| `ZEGO_APP_ID` | Production ZegoCloud App ID integer | Config |
| `ZEGO_SERVER_SECRET` | Production ZegoCloud 32-char server secret | Secret |
| `GROQ_API_KEY` | Production Groq API key (`gsk_...`) | Secret |
| `SLACK_WEBHOOK_URL` | Webhook URL for critical threshold alerts | Secret |
| `SENTRY_DSN` | Sentry ingest URL for error telemetry | Config |

---

## 4. Health Checks & WebSocket Requirements

1. **HTTP Probes**:
   - Liveness Probe: `GET /liveness` (returns `{"status": "alive"}`).
   - Readiness Probe: `GET /readiness` (verifies MongoDB ping; returns `{"status": "ready"}`).
   - Comprehensive Health: `GET /health` (verifies both MongoDB and Redis).
2. **WebSocket Keep-Alives**:
   - Engine.IO ping interval: 25 seconds; ping timeout: 20 seconds.
   - Cloud proxy/load balancer must have WebSocket timeout configured to >= 60 seconds to prevent premature disconnections during teleconsultations.

---

## 5. Estimated Infrastructure Cost (Pilot Scale)

*Note: These figures represent realistic industry estimates for planning purposes, not guaranteed vendor quotes.*

| Service Component | Vendor & Plan | Estimated Monthly Cost |
| :--- | :--- | :---: |
| Backend Compute | Render Standard (2 GB RAM, 1 CPU, 0 sleep) | ~$25.00 |
| Cache & Message Broker | Render Managed Redis / Redis Cloud (250 MB) | ~$10.00 |
| Database | MongoDB Atlas (Shared M2/M5 or Dedicated M10) | ~$25.00 – $57.00 |
| Telehealth RTC | ZegoCloud Pay-As-You-Go (10,000 free monthly mins) | $0.00 (within free tier) |
| Payments | Razorpay (2% per transaction standard gateway fee) | Transactional |
| Error Monitoring | Sentry Developer Tier | $0.00 |
| **Total Estimated Pilot Cost** | **Monthly Core Infrastructure** | **~$60.00 – $92.00 / month** |

---

## 6. Manual Owner Approval & Action Steps

To enact the production deployment, the platform owner must execute these steps manually:
1. **Cloud Account Verification**: Log into Render / AWS / DigitalOcean.
2. **Create Managed Redis Instance**: Provision Redis with TLS and retain connection URI.
3. **Configure Environment Secrets**: Copy production values into the cloud provider's Secret Environment settings.
4. **Trigger Deployment**: Connect the Git repository and deploy using `render.yaml`.
5. **Verify Endpoint**: Confirm `curl https://<app-domain>/health` returns `status: ok`.
