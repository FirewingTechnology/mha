# PHASE 11.6 — ENVIRONMENT VARIABLE CHECKLIST (NAMES ONLY)

## 1. Backend (`mental_health_backend/.env` — Staging Isolated)
- **Runtime & Authority**: `ENVIRONMENT`, `DEBUG` (`False`), `HOST` (`127.0.0.1`), `PORT` (`8001`), `DATABASE_AUTHORITY` (`MONGODB_PRIMARY`)
- **Database & Redis (Staging Isolated)**: `MONGODB_URI`, `REDIS_URL`, `REDIS_SOCKETIO_URL`, `ENABLE_REDIS_SOCKETIO`
- **Crypto (High-Entropy, Unique to Staging)**: `JWE_SECRET_KEY`, `FERNET_SECRET`, `SECRET_KEY`, `SESSION_SECRET`
- **CORS & Policy**: `ALLOWED_ORIGINS`, `PLATFORM_COMMISSION_PERCENT` (`15`), `MIN_SESSION_RESERVE_MINUTES` (`5`)
- **Sandbox / Staging Integrations**: `RAZORPAY_KEY_ID` (`rzp_test_*`), `RAZORPAY_KEY_SECRET`, `RAZORPAY_WEBHOOK_SECRET`, `ZEGO_APP_ID`, `ZEGO_SERVER_SECRET` (exact 32 bytes for Token04), `ZEGO_JOIN_BASE_URL` (optional), `GROQ_API_KEY`, `OPENAI_API_KEY`, `GEMINI_API_KEY`, `CLOUDINARY_CLOUD_NAME`, `CLOUDINARY_API_KEY`, `CLOUDINARY_API_SECRET`, `SENTRY_DSN`

## 2. Frontend & Web
- **Admin (`mental_health_admin/.env`)**: `VITE_API_URL`, `VITE_SOCKET_URL`
- **Website (`nivara_web/.env.local`)**: `NEXT_PUBLIC_API_URL`, `NEXT_PUBLIC_SOCKET_URL`

## 3. Mobile (`mental_health_flutter` `--dart-define`s)
- `API_BASE_URL` (`https://nivara-api.187.126.121.78.nip.io` for staging builds)
- `ZEGO_APP_ID`, `RAZORPAY_KEY_ID` (test key only)
