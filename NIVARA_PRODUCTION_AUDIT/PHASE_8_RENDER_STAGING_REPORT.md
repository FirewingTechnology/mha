# PHASE 8 — RENDER STAGING DEPLOYMENT REPORT

**Descriptor:** `mental_health_backend/render.yaml`  
**Date:** 2026-12-02  

---

## 1. Staging Services & Commands Verified

| Service | Type | Start Command | Health / Schedule | Status |
| :--- | :--- | :--- | :--- | :--- |
| **`nivara-backend`** | Web (`starter`, `singapore`) | `uvicorn app.main:app --host 0.0.0.0 --port $PORT --workers 2` | `/health` (`autoDeploy: false`) | **READY IN `render.yaml`, NOT DEPLOYED** |
| **`nivara-outbox-worker`** | Worker (`starter`, `singapore`) | `python -m app.db.mongo_outbox.mongo_outbox_worker` | `OUTBOX_POLL_INTERVAL_SECONDS=5` | **READY IN `render.yaml`, NOT DEPLOYED** |
| **`nivara-reconcile-ledger`** | Cron (`singapore`) | `python -m app.db.dual_write.reconcile_financial_ledger` | `0 2 * * *` (UTC daily) | **READY IN `render.yaml`, NOT DEPLOYED** |

---

## 2. Required Environment Variable Names (Values Never Printed)

- **Authority & Runtime:** `ENVIRONMENT`, `PORT`, `HOST`, `ALLOWED_ORIGINS`, `DATABASE_AUTHORITY` (`MONGODB_PRIMARY`), `OUTBOX_POLL_INTERVAL_SECONDS`
- **Datastores (Dedicated Staging Isolation Required):** `MONGODB_URI`, `DATABASE_URL`, `REDIS_URL`, `REDIS_SOCKETIO_URL`, `ENABLE_REDIS_SOCKETIO`
- **Cryptography:** `SECRET_KEY`, `SESSION_SECRET`, `JWE_SECRET_KEY`, `FERNET_SECRET`
- **Payments & Policy:** `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET`, `RAZORPAY_WEBHOOK_SECRET`, `PLATFORM_COMMISSION_PERCENT` (`15`)
- **Telehealth & AI:** `ZEGO_APP_ID`, `ZEGO_SERVER_SECRET`, `GROQ_API_KEY`, `OPENAI_API_KEY`
- **Media & Telemetry:** `CLOUDINARY_CLOUD_NAME`, `CLOUDINARY_API_KEY`, `CLOUDINARY_API_SECRET`, `SENTRY_DSN`, `SLACK_WEBHOOK_URL`

## 3. Deployment Status & Owner Approval Gate

- **Deployment Status:** **NOT DEPLOYED** (awaiting owner approval of Render infrastructure costs and dashboard secret provisioning).
- **Database Authority:** Locked to `MONGODB_PRIMARY`.
