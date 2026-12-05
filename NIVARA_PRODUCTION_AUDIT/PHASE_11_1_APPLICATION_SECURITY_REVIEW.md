# PHASE 11.1 — APPLICATION SECURITY REVIEW

## 1. Secrets & Credentials
- `git diff` scan for live Razorpay keys (`rzp_live`, `sk_live`), PEM private keys, and credentialed MongoDB/PostgreSQL URIs returned **0 matches**.
- Environment files (`.env`, `.env.local`) remain untracked and excluded from Git.
- Production `DATABASE_AUTHORITY` policy remains **`MONGODB_PRIMARY`** (unchanged).

## 2. Backend Security Controls Verified
- **Monetary & Wallet Integrity**: Integer-paise validation, fail-closed Redis lock handling, atomic conditional balance checks, and hold double-release prevention.
- **Payment & Refund Integrity**: Razorpay signature/idempotency protections, admin-only refund authorization, duplicate refund prevention, and debit-direction settlement recording.
- **Access Control**: `check_professional_approval` denies `isApproved != True` (including missing field); appointment ownership and debug/call summary auth guards enforced; revoked session & spoofed tenant headers rejected.

## 3. Client & Web Security Notes
- **`mental_health_flutter/`**:
  - Removed `android:usesCleartextTraffic="true"` from `AndroidManifest.xml`.
  - Added `CAMERA`, `RECORD_AUDIO`, `MODIFY_AUDIO_SETTINGS`, `BLUETOOTH`, `BLUETOOTH_CONNECT`, `WAKE_LOCK`, `POST_NOTIFICATIONS`, `ACCESS_NETWORK_STATE` and iOS usage descriptions.
  - **Pre-existing caveat noted**: `lib/services/auth_service.dart` (L41–58) retains a pre-existing `HARDCODED ADMIN BYPASS` for `admin@mentalhealth.app` (outside Phase 11 scope; tracked for removal before production release).
- **`mental_health_founder_app/`**:
  - Token persistence uses `FlutterSecureStorage`; `allowedFounderRoles` (`founder`, `super_admin`, `admin`) enforced; `INTERNET` permission declared.
- **`nivara_web/`**:
  - `/privacy`, `/terms`, and `/refund` are clearly labeled `[DRAFT — PENDING LEGAL & OWNER REVIEW]` prior to production legal sign-off.
  - Production HTTPS, HSTS, and `Secure`/`HttpOnly`/`SameSite` cookie flags must be enforced at the Nginx/CloudPanel reverse proxy and backend session config.
