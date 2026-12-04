# PHASE 9.1 — STAGING SECRET INVENTORY

**Date:** 2026-12-04  
*(Variable names only — zero secret values stored or printed.)*

---

## 1. Required Render Staging Environment Variables (`sync: false`)

- **Network & Authority:** `ALLOWED_ORIGINS`, `DATABASE_AUTHORITY` (`MONGODB_PRIMARY`), `ENVIRONMENT` (`staging` for staging deploy)
- **Isolated Staging Datastores:** `MONGODB_URI`, `DATABASE_URL`, `REDIS_URL`, `REDIS_SOCKETIO_URL`
- **Cryptography:** `SECRET_KEY`, `SESSION_SECRET`, `JWE_SECRET_KEY`, `FERNET_SECRET`
- **Payments (Sandbox Only):** `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET`, `RAZORPAY_WEBHOOK_SECRET`
- **Telehealth & AI:** `ZEGO_APP_ID`, `ZEGO_SERVER_SECRET`, `GROQ_API_KEY`, `OPENAI_API_KEY`
- **Media & Telemetry:** `CLOUDINARY_CLOUD_NAME`, `CLOUDINARY_API_KEY`, `CLOUDINARY_API_SECRET`, `SENTRY_DSN`, `SLACK_WEBHOOK_URL`

## 2. Flutter Release Signing Secrets (Outside Git)
- `NIVARA_KEYSTORE_PATH`, `NIVARA_KEYSTORE_PASSWORD`, `NIVARA_KEY_ALIAS`, `NIVARA_KEY_PASSWORD` (or `android/key.properties`).

## 3. Provisioning Status
- `RENDER_API_KEY`: **MISSING** (`False`)
- `STAGING_BACKEND_URL`: **MISSING** (`False`)
- `NIVARA_KEYSTORE_PATH`: **MISSING** (`False`)
- **Status:** **BLOCKED — AWAITING OWNER SECRET PROVISIONING.**
