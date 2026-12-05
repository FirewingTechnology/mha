# 08 — Security Audit

**Audit Date:** 2026-12-05  
**Scope:** Authentication, Authorization, IDOR, Debug Endpoints, Secrets, Transport, Client Security

---

## Critical Findings

1. **Unauthenticated Appointment Reschedule & Delete (`mental_health_backend/app/services/appointment_routes.py:838-897`):** `# current_user` is commented out on `PUT /appointments/{id}/reschedule` and `DELETE /appointments/{id}`.
2. **Unauthenticated Debug & Profile-Overwrite Endpoints:**
   - `DELETE /auth/google/debug/clear_states` (`google_route.py:427-435`) — wipes all OAuth CSRF states.
   - `PUT/POST /patient/complete-profile/{user_id}` (`google_route.py:440-442+`) — unauthenticated arbitrary profile overwrite.
   - `GET /api/wallet/call` (`wallet_routes.py:62-72`) — unauthenticated `calls` table leak.
   - `GET /api/ai/consultation/summary/{session_id}` (`ai_consultation_routes.py:83-93`) — unauthenticated clinical summary exposure.
3. **Financial Authorization & Manipulation Flaws:** `wallet_hold_routes.py:11-120` (negative amount + IDOR) and `payment_hardened_routes.py:591-707` (unauthorized `POST /api/payments/refund`).
4. **Founder App Lacks Role Check & Persistent Secure Storage (`mental_health_founder_app/lib/services/auth_service.dart`, `secure_storage_service.dart`):** Accepts any `'admin'` user and stores tokens in-memory only.

## High Findings

1. **Revoked Sessions Not Rejected (`mental_health_backend/app/utils/auth_guard.py:114-117`):** Queries `sessions_collection` for `isActive: True` but ignores `None` result; refresh token `exp` is not checked (`L71-90`); `jwt_tokens.py:26,34` uses `datetime.now()` (local) while `auth_guard.py:64` uses `datetime.utcnow()`.
2. **Client-Spoofable `X-Tenant-ID` (`mental_health_backend/app/utils/tenant_middleware.py:9-35`):** Trusts caller header without verifying user membership.
3. **Appointment IDOR (`appointment_routes.py:388-418, 790-831`):** `get_appointment_by_id` and `update_status` do not verify participant ownership.
4. **Inconsistent `isApproved` Gate (`app/utils/approval_middleware.py`):** Missing on appointment, prescription, availability, and meet routes.
5. **Client-Side OpenAI / ElevenLabs Keys & Hardcoded Razorpay Test Keys (`mental_health_flutter`):** `ai_chat_repository_impl.dart`, `payment_service.dart:77`, `payments_controller.dart:58`.
6. **Cleartext HTTP Enabled in Android (`mental_health_flutter/android/app/src/main/AndroidManifest.xml`):** `android:usesCleartextTraffic="true"`.

## Medium Findings

1. **In-Memory Rate Limiter (`app/utils/rate_limiter.py:12-14`):** Not backed by Redis; uses `request.client.host` instead of `X-Forwarded-For` behind Nginx.
2. **Razorpay Webhook Secret Fallback (`payment_hardened_routes.py:740`):** Falls back to `RAZORPAY_KEY_SECRET` if `RAZORPAY_WEBHOOK_SECRET` is unset.
3. **Admin Portal Missing RBAC & Token Refresh (`mental_health_admin/src/App.jsx`, `axios.js`):** All admins see Founder/Role routes; logout leaves `adminRefreshToken` in `localStorage`.
4. **Website Missing Security Headers (`nivara_web/next.config.ts`):** No CSP, HSTS, or `X-Frame-Options`.

## Positive Security Controls Observed

- `app/config/security_config.py:16-150` strictly rejects demo cryptographic defaults in production and enforces key lengths.
- Staging `/api/admin/metrics/overview` and `/api/founder-os/metrics` return `HTTP 401` when unauthenticated.
- `mental_health_flutter/android/app/build.gradle.kts` fails closed on release builds without externalized keystore credentials.
