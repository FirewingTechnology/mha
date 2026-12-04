# FINAL CLOUD DEPLOYMENT READINESS (`render.yaml` & `docker-compose.yml`)

**Target:** `mental_health_backend/render.yaml` & `mental_health_backend/docker-compose.yml`  
**Audited Commit:** `f950962`  
**Audit Date:** 2026-12-02  

---

## 1. Render Service Definitions (`mental_health_backend/render.yaml`)

| Service | Type & Plan | Start Command | Status |
| :--- | :--- | :--- | :--- |
| **`nivara-backend`** | `web`, `starter` (non-sleeping, `singapore`) | `uvicorn app.main:app --host 0.0.0.0 --port $PORT --workers 2` (healthCheckPath `/health`, `autoDeploy: false`) | **DEFINED, NOT DEPLOYED** |
| **`nivara-outbox-worker`** | `worker`, `starter` (`singapore`) | `python -m app.db.mongo_outbox.mongo_outbox_worker` (`OUTBOX_POLL_INTERVAL_SECONDS=5`) | **DEFINED, NOT DEPLOYED** |
| **`nivara-reconcile-ledger`** | `cron`, `0 2 * * *` (`singapore`) | `python -m app.db.dual_write.reconcile_financial_ledger` | **DEFINED, NOT DEPLOYED** |

---

## 2. Missing Production Secrets (Variable Names Only)

All `sync: false` variables in `render.yaml` must be populated in the Render dashboard prior to deployment (never stored in Git):
- **Network:** `ALLOWED_ORIGINS`
- **Datastores:** `MONGODB_URI`, `DATABASE_URL`, `REDIS_URL`, `REDIS_SOCKETIO_URL`
- **Cryptography:** `SECRET_KEY`, `SESSION_SECRET`, `JWE_SECRET_KEY`, `FERNET_SECRET`
- **Payments:** `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET`, `RAZORPAY_WEBHOOK_SECRET`
- **Telehealth RTC:** `ZEGO_APP_ID`, `ZEGO_SERVER_SECRET`
- **AI & Media/Telemetry:** `GROQ_API_KEY`, `OPENAI_API_KEY`, `CLOUDINARY_CLOUD_NAME`, `CLOUDINARY_API_KEY`, `CLOUDINARY_API_SECRET`, `SENTRY_DSN`, `SLACK_WEBHOOK_URL`

---

## 3. Infrastructure & Rollback Assessment

- **Database Separation:** Staging/dev PostgreSQL (`nivara_5ip8` on Render Oregon) was verified for schema and ETL. Dedicated production PostgreSQL, MongoDB Atlas, and Redis instances must be isolated from staging before launch.
- **Database Authority:** `DATABASE_AUTHORITY` is explicitly locked to `MONGODB_PRIMARY` in `render.yaml` and `docker-compose.yml`.
- **Rollback Procedure:** `CutoverManager` fails closed to `MONGODB_PRIMARY`; `autoDeploy: false` prevents unapproved deploys.
- **Git Remote Sync:** Local branch `remediation/p0-blockers` (`f950962`) is **not pushed** to `origin` (`permission denied` on `AmolLondhe1234/mha.git`).

**Verdict:** Deployment descriptors are ready, but **cloud deployment, secret provisioning, and remote git push are not completed**.
