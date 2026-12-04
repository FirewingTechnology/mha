# PHASE 9.1 — DEPLOYMENT COST AND OWNER APPROVAL REVIEW

**Descriptor:** `mental_health_backend/render.yaml`  
**Date:** 2026-12-04  

---

## 1. Render Services & Estimated Monthly Cost

| Service Name | Type | Plan (`render.yaml`) | Region | Startup Command | Est. Monthly Cost (Verify in Render Billing) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **`nivara-backend`** | `web` | `starter` (non-sleeping) | `singapore` | `uvicorn app.main:app --host 0.0.0.0 --port $PORT --workers 2` | ~\$7 / mo |
| **`nivara-outbox-worker`** | `worker` | `starter` | `singapore` | `python -m app.db.mongo_outbox.mongo_outbox_worker` | ~\$7 / mo |
| **`nivara-reconcile-ledger`** | `cron` | cron (`0 2 * * *` UTC) | `singapore` | `python -m app.db.dual_write.reconcile_financial_ledger` | Usage-based (~\$1+ / mo min) |

## 2. Database, Redis, Health & Monitoring Requirements

- **Dedicated Staging Datastores:** Isolated staging PostgreSQL 15+ (`?ssl=require`), isolated staging MongoDB Atlas (`w="majority"`), and isolated staging Redis (for distributed locks + Socket.IO).
- **Health Check:** `/health` configured on `nivara-backend` (`autoDeploy: false`).
- **Expected Worker Behavior:** `MongoOutboxWorker` polls `mongo_outbox_events` every `5s` (`OUTBOX_POLL_INTERVAL_SECONDS=5`), commits to PostgreSQL first, then marks MongoDB `PROCESSED`, with graceful `SIGINT`/`SIGTERM` shutdown.
- **Backup & Monitoring:** Automated MongoDB Atlas snapshots + Render PostgreSQL backups; Sentry (`SENTRY_DSN`) + Slack (`SLACK_WEBHOOK_URL`) alerting.
- **Owner Approval Status:** **PENDING** — no paid services were created.
