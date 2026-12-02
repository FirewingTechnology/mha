# 09 — Infrastructure, Cloud Deployment & DevOps Audit

**Auditor**: Independent Principal Systems & Security Auditor  
**Date**: November 2026  

---

## 1. Executive Summary

The infrastructure assessment evaluated containerization artifacts, deployment manifests, environment orchestration, monitoring capabilities, and operational reliability across the NIVARA platform.

The current infrastructure configuration displays **significant readiness gaps that preclude a reliable production launch**, including sleep-mode risks on free cloud hosting, missing environment parameters in deployment descriptors, and broken container definitions.

---

## 2. Cloud Deployment Analysis (`render.yaml`)

The primary cloud deployment descriptor for the backend is `mental_health_backend/render.yaml`:
```yaml
services:
  - type: web
    name: mha-backend
    env: python
    plan: free
    buildCommand: pip install --upgrade pip && pip install -r requirements.txt
    startCommand: python run.py
    envVars:
      - key: MONGODB_URI
        sync: false
      - key: SECRET_KEY
        sync: false
      - key: HOST
        value: 0.0.0.0
      - key: PORT
        value: 8000
```

### Critical Cloud Deficiencies:
1. **Free Tier Sleep Inactivity (`plan: free`)**:
   - On Render's free tier, containers **spin down after 15 minutes of inactivity**.
   - Waking a spun-down instance takes **50 to 90 seconds** (cold start).
   - *Clinical & Operational Consequence*: If a patient attempts an urgent crisis intervention, accesses a self-talk session, or initiates an audio/video consultation while the container is asleep, the connection will time out. For a mental health platform with crisis escalation, **free-tier sleeping containers are unacceptable**.
2. **WebSockets / Socket.IO Disconnection**:
   - Spun-down or restarting instances sever all active Socket.IO connections and destroy transient room memberships.
3. **Incomplete Environment Variable Declarations**:
   - `render.yaml` only declares `MONGODB_URI` and `SECRET_KEY`.
   - It omits `SESSION_SECRET`, `JWE_SECRET_KEY`, `FERNET_SECRET`, `REDIS_URL`, `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET`, `ZEGO_APP_ID`, and `ZEGO_SERVER_SECRET`.
   - Without `SESSION_SECRET`, the backend raises a fatal `RuntimeError` at startup.

---

## 3. Containerization Audit (`Dockerfile` & `docker-compose.yml`)

### 3.1. Dockerfile (`mental_health_backend/Dockerfile`)
- Uses official `python:3.11-slim` base image.
- Installs `build-essential` and `curl` before cleaning apt caches.
- Runs `uvicorn app.main:app --host 0.0.0.0 --port 8000 --workers 4`.
- *Assessment*: Clean and lightweight production container specification.

### 3.2. Docker Compose (`docker-compose.yml`) Deficiencies
```yaml
services:
  backend:
    build: .
    ports:
      - "8000:8000"
    environment:
      - MONGODB_URI=${MONGODB_URI}
      - REDIS_URL=redis://redis:6379
      - JWT_SECRET_KEY=${JWT_SECRET_KEY}
      - STRIPE_API_KEY=${STRIPE_API_KEY}
      - OPENAI_API_KEY=${OPENAI_API_KEY}
    depends_on:
      - redis
```
- **Defects**:
  1. Specifies `STRIPE_API_KEY`, but the application uses **Razorpay**, not Stripe.
  2. Specifies `JWT_SECRET_KEY`, but code expects `SECRET_KEY` and `JWE_SECRET_KEY`.
  3. Fails to supply `SESSION_SECRET`, causing `app/main.py` to immediately abort with:
     `RuntimeError: CRITICAL: SESSION_SECRET environment variable is not set.`
  4. Fails to link or define a MongoDB service container, assuming external MongoDB without documentation.

---

## 4. Monitoring, Telemetry & Observability

### 4.1. Sentry Integration
- Sentry SDK is integrated into:
  - `mental_health_backend/app/main.py` lines 8–10, 117–125 (tracing sample rate 1.0).
  - `mental_health_flutter/lib/main.dart` lines 8–15.
- Provides real-time exception reporting, stack traces, and device telemetry.

### 4.2. Health-Check Endpoints
In `app/main.py`:
- `GET /health`: Basic health returning status of MongoDB and Redis.
- `GET /health/detailed`: Deep diagnostic health verifying connectivity to:
  - MongoDB (`client.server_info()`)
  - Redis (`redis_manager.is_healthy()`)
  - Firebase Admin (`firebase_admin._apps`)
  - Razorpay Client (`razorpay.Client`)
  - ZegoCloud App ID (`ZEGO_APP_ID`)
- `GET /liveness` & `GET /readiness`: Kubernetes / cloud load-balancer compatible probes.

---

## 5. CI/CD Pipelines & GitHub Workflows

Inspection of `.github/workflows/` (if present) reveals basic workflow skeletons, but lack of automated deployment gates:
- No automated linting check enforcing zero ESLint errors before merging frontend code.
- No automated backend pytest execution gate.
- No automated Docker build and container scan (e.g., Trivy / Snyk) in CI.

---

## 6. Recommended Infrastructure Stack for Pilot Launch

To support a safe, reliable real-world pilot with up to 500 active patients and 50 healthcare providers:

1. **Backend Compute**:
   - Containerized deployment on a continuous (non-sleeping) PaaS or cloud VM (e.g., Render Paid Standard $25/mo, AWS ECS Fargate, or DigitalOcean App Platform).
   - Minimum 2 vCPU, 2 GB RAM with at least 2 replica instances behind an Application Load Balancer.
2. **Managed Datastores**:
   - **MongoDB Atlas** (M10 cluster minimum, enabling automated point-in-time recovery and continuous backup).
   - **Managed Redis** (AWS ElastiCache, Upstash, or Redis Cloud) with persistence enabled (AOF/RDB) for reliable wallet locking and socket pub/sub.
3. **Frontend CDN**:
   - `mental_health_admin`: Cloudflare Pages / Vercel.
   - `nivara_web`: Vercel Pro (ensuring edge rendering and image optimization).
