# NIVARA — Master Engineering Audit: Executive Summary

**Audit Date:** 2026-12-05  
**Repository:** `D:\mha\mha\`  
**Actual Git Branch & HEAD:** `main` / `stage` at `a840aac` (remote `upstream`: `https://github.com/FirewingTechnology/mha.git`)  
**Previous Baseline Referenced:** `remediation/p0-blockers` @ `f950962` (merged into `main` & `stage` and deleted)  
**Final Engineering Verdict:** **C. NOT READY — CRITICAL TECHNICAL ISSUES EXIST**

---

## 1. Executive Summary

An independent, strictly read-only source code audit, automated test execution, and live staging verification (`https://nivara-api.187.126.121.78.nip.io`) was conducted across all five NIVARA applications: `mental_health_backend/`, `mental_health_flutter/`, `mental_health_admin/`, `mental_health_founder_app/`, and `nivara_web/`.

While the platform has a **working staging deployment** on Hostinger VPS (`187.126.121.78` with PostgreSQL 16, MongoDB 8.0, Redis, Alembic 6/6 migrations, and Nginx/Let's Encrypt) and **125/129 backend tests passing** (4 skipped), deep code inspection uncovered **Critical P0 security, financial ledger, and functional gaps** that make the ecosystem **NOT READY for production or controlled clinical pilot** without remediation:

1. **Critical Backend Financial & Auth Defects:**
   - Unauthenticated appointment reschedule and delete (`app/services/appointment_routes.py:838-897`, `# current_user` commented out).
   - Negative-amount infinite-money glitch and missing ownership/atomicity checks in `app/services/wallet_hold_routes.py:11-120`.
   - Settlement payout recorded as a **credit** (`toUserId`) instead of a debit in `wallet_transactions` (`app/services/settlement_routes.py:105-120`), inflating `get_wallet_balance()` after payout.
   - Razorpay payment callback idempotency checks `idempotency_key` only (allowing double-credit on same `razorpay_payment_id`), and `POST /api/payments/refund` allows self-refunds / non-admin refunds (`app/services/payment_hardened_routes.py:483-707`).
   - `InverseSyncManager` writes materialized balances to `db["wallets"]` instead of `db["wallet"]` (`app/db/dual_write/inverse_sync_manager.py:127`).
   - Unauthenticated debug/profile-overwrite endpoints (`google_route.py:427-442+`, `wallet_routes.py:62-72`, `ai_consultation_routes.py:83-93`).
   - Legacy `ping_engine.py:96-99` still running an 80/20 float split alongside the 85/15 integer-paise settlement engine.
2. **Mobile App (`mental_health_flutter`) Gaps:**
   - ZegoCloud audio/video calling is **not implemented** in `lib/` (`zego_uikit_prebuilt_call` has 0 imports; `VideoCallScreen`/`AudioCallScreen` are UI stubs).
   - Patient/Professional registration drops Step 2/3 fields; `SplashScreen` routes non-patient roles to `AppRouter.admin`; 10+ screens are static placeholders; Android/iOS manifests lack camera/mic permissions.
3. **Founder App (`mental_health_founder_app`) Gaps:**
   - `SecureStorageService` is **in-memory only** (sessions lost on app restart); no Founder role validation; no `/api/founder-os/metrics` integration; missing `INTERNET` permission in main `AndroidManifest.xml`.
4. **Admin & Website (`mental_health_admin`, `nivara_web`) Gaps:**
   - Admin has 0 automated tests, no RBAC UI enforcement, and hardcoded mock KPIs/unwired forms on `RoleManagement`, `BroadcastCenter`, `ContentHub`, `MedicalOpsCenter`, and `FounderOS`.
   - Website has 28 static/ComingSoon routes, `/experts/[id]` uses static data (404s for live backend experts), 7 broken links, `/contact` form has no `onSubmit`, 74 ESLint errors, and 0 automated tests.

---

## 2. Ecosystem Completion Scorecard (Realistic)

| Application | Overall Score | Verdict | Key Automated Checks |
|---|---:|---|---|
| `mental_health_backend/` | **72%** | Not Ready (P0 Security/Financial Bugs) | `pytest`: 125 passed, 4 skipped |
| `mental_health_flutter/` | **54%** | Not Ready (No Zego SDK, Stubs) | `flutter test`: 20 passed; `analyze`: 142 issues |
| `mental_health_admin/` | **64%** | Conditional (0 Tests, Mock Pages) | `eslint`: 0 errors; `vite build`: Pass |
| `mental_health_founder_app/` | **48%** | Not Ready (In-Memory Storage) | `flutter test`: 7 passed; `analyze`: 6 infos |
| `nivara_web/` | **52%** | Not Ready (74 Lint Errors, Broken Links) | `tsc`: 0 errors; `eslint`: 74 errors, 72 warnings |
| **NIVARA Ecosystem** | **58%** | **C. NOT READY** | Staging live (`200 OK`), P0 blockers remain |
