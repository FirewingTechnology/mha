# PHASE 9 — STAGING INFRASTRUCTURE REPORT

**Repository:** `D:\mha\mha\`  
**Branch:** `remediation/p0-blockers`  
**Base Commit:** `f950962` (+ Phase 8 uncommitted remediations in working tree)  
**Date:** 2026-12-02  

---

## 1. Stage 0 Baseline Verification

- **Branch / HEAD:** `remediation/p0-blockers` at `f9509628ddaa88977f636cc15cb5f0869236586d`.
- **Phase 8 Working Tree Changes:** `.gitignore`, `mental_health_flutter/android/app/build.gradle.kts`, 10 `mental_health_admin/src/` JSX files, `nivara_web/src/lib/api.ts`, `nivara_web/src/app/experts/page.tsx`, and `NIVARA_PRODUCTION_AUDIT/FINAL_*.md` + `PHASE_8_*.md`.
- **Migrations:** 6 / 6 Alembic migrations (`0001_foundation` → `0006_slot_unique_constraint`) verified on Render dev PostgreSQL 18.7.

---

## 2. Render Staging Service Specification (`mental_health_backend/render.yaml`)

**Deployment Status:** **BLOCKED — AWAITING OWNER APPROVAL & CREDENTIALS** (no paid resources created or deployed).

| Service Name | Type | Plan (`render.yaml`) | Region | Startup Command | Est. Monthly Cost (Render Baseline) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **`nivara-backend`** | `web` | `starter` (non-sleeping) | `singapore` | `uvicorn app.main:app --host 0.0.0.0 --port $PORT --workers 2` | ~\$7/mo (verify in Render billing) |
| **`nivara-outbox-worker`** | `worker` | `starter` | `singapore` | `python -m app.db.mongo_outbox.mongo_outbox_worker` | ~\$7/mo (verify in Render billing) |
| **`nivara-reconcile-ledger`** | `cron` | cron (`0 2 * * *` UTC) | `singapore` | `python -m app.db.dual_write.reconcile_financial_ledger` | Usage-based (~ \$1+/mo min) |

### Required Secret Variable Names (Values Never Printed)
- `ENVIRONMENT`, `PORT`, `HOST`, `ALLOWED_ORIGINS`, `DATABASE_AUTHORITY` (`MONGODB_PRIMARY`)
- `MONGODB_URI`, `DATABASE_URL`, `REDIS_URL`, `REDIS_SOCKETIO_URL`, `ENABLE_REDIS_SOCKETIO`
- `SECRET_KEY`, `SESSION_SECRET`, `JWE_SECRET_KEY`, `FERNET_SECRET`
- `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET`, `RAZORPAY_WEBHOOK_SECRET`, `PLATFORM_COMMISSION_PERCENT` (`15`)
- `ZEGO_APP_ID`, `ZEGO_SERVER_SECRET`, `GROQ_API_KEY`, `OPENAI_API_KEY`
- `CLOUDINARY_CLOUD_NAME`, `CLOUDINARY_API_KEY`, `CLOUDINARY_API_SECRET`, `SENTRY_DSN`, `SLACK_WEBHOOK_URL`

### Database Connection Requirements
- Isolated staging **PostgreSQL 15+** (`?ssl=require` for `asyncpg`), isolated staging **MongoDB Atlas** (`w="majority"`), and isolated staging **Redis**.
