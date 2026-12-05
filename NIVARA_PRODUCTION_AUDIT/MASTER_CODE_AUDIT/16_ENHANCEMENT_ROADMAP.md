# 16 — Prioritized Engineering Enhancement Roadmap

**Audit Date:** 2026-12-05

---

## P0 — Critical Security, Data Integrity & Financial Blockers (Immediate)

| App | File / Module | Issue | Recommended Fix | Effort | Acceptance Criteria & Verification |
|---|---|---|---|---|---|
| Backend | `appointment_routes.py:838-897` | Unauth reschedule/delete + IDOR on get/status | Restore `Depends(get_current_user)`, enforce participant/admin ownership, add slot collision check & PG dual-write | 0.5d | Unauth returns `401`; non-owner returns `403`; pytest integration test passes |
| Backend | `wallet_hold_routes.py:11-120` | Negative amount credit + IDOR + non-atomic hold | Enforce `amount > 0` & `actual_amount >= 0`, verify `hold["userId"] == current_user`, use atomic `find_one_and_update` | 0.5d | Negative amount returns `400/422`; cross-user returns `403`; concurrent pytest passes |
| Backend | `settlement_routes.py:105-120` | Payout recorded as credit (`toUserId`) + race | Record `fromUserId: professionalId`, `toUserId: "ADMIN_SYSTEM"`, atomic `find_one_and_update` on `status == "pending"` | 0.5d | `get_wallet_balance()` decreases after payout; 0-paise reconciliation passes |
| Backend | `payment_hardened_routes.py:483-707` | Callback double-credit + self-refunds | Enforce unique `razorpay_payment_id` idempotency, wrap wallet credit in transaction/atomic guard, restrict `/refund` to admin/verified policy | 1d | Duplicate `razorpay_payment_id` with new key returns idempotent replay; non-admin refund returns `403` |
| Backend | `inverse_sync_manager.py:127` | Writes to `db["wallets"]` | Change to `db["wallet"]` | 0.25d | Inverse sync test verifies `db["wallet"]` updated |
| Backend | `google_route.py`, `wallet_routes.py`, `ai_consultation_routes.py` | Unauth debug & profile-overwrite routes | Remove debug route or gate behind admin/non-prod; add `get_current_user` + ownership checks | 0.5d | Unauth requests return `401/404` |
| Founder App | `secure_storage_service.dart`, `auth_service.dart`, `AndroidManifest.xml` | In-memory storage, no role check, no `INTERNET` perm | Add `flutter_secure_storage`, enforce `founder`/`super_admin` role, add `INTERNET` to main manifest | 1d | Token persists across app restart; standard admin rejected; release APK connects |

## P1 — Core User Journey & Functional Blockers

| App | File / Module | Issue | Recommended Fix | Effort | Acceptance Criteria & Verification |
|---|---|---|---|---|---|
| Backend | `ping_engine.py`, `live_session_routes.py`, `wallet_service.py` | 80/20 float split, shortfall loss, missing `logger`, lockless fallback | Deprecate/route `ping_engine` to 85/15 integer paise `end_session_atomically`; import `logger`; fail closed if Redis lock fails | 1.5d | Zero 80/20 payouts; `NameError` eliminated; concurrency tests pass |
| Backend | `auth_guard.py`, `tenant_middleware.py`, `approval_middleware.py` | Revoked sessions accepted, spoofable tenant, partial `isApproved` | Reject when `active_session is None`, enforce refresh `exp`, validate tenant membership, wire `check_professional_approval` across pro routes | 1.5d | Logged-out JWT returns `401`; unapproved pro returns `403` |
| Backend | `mongo_outbox_worker.py`, `outbox_manager.py` | Drops unhandled events, `PROCESSING` sticks | Fail/DLQ unhandled events instead of `return True`; add stale `PROCESSING` timeout recovery | 1d | Crash recovery test re-claims & processes event |
| Flutter | `VideoCallScreen`, `AudioCallScreen`, `ActiveConsultationScreen` | Zego SDK unimplemented | Integrate `zego_uikit_prebuilt_call` with backend Zego token + add Android/iOS permissions + remove `usesCleartextTraffic` | 3–4d | 2-device audio/video call succeeds on physical devices |
| Flutter | `splash_screen.dart`, `patient_register_screen.dart`, `professional_register_screen.dart`, `api_client.dart` | Role routing, dropped fields, refresh endpoint mismatch | Route pros to `ProviderShell`, send Step 2/3 payloads, align `/refresh-token` & logout redirect | 2d | Patient & Pro E2E onboarding + refresh verified |
| Admin | `RefundsManager`, `SafetyCenter`, `AuditLogsViewer`, `BroadcastCenter`, `RoleManagement`, `App.jsx` | Missing pagination UI, unwired forms, no RBAC | Add pagination controls & `isError` UI, wire Broadcast/Role APIs, enforce role-based route guards, add Vitest/Playwright smoke tests | 3d | All admin actions persist; unauthorized roles blocked |
| Website | `Footer.tsx`, `CommandPalette.tsx`, `/experts/[id]`, `/contact`, ESLint | Broken links, static `/experts/[id]`, no `onSubmit`, 74 lint errors | Create `/privacy`, `/terms`, `/refund`, fix `/faq` & `/categories`, wire `/experts/[id]` to live API, wire `/contact`, fix 74 ESLint errors | 2–3d | `npm run lint` = 0 errors; 0 broken links; live expert details load |

## P2 — Performance, Reliability & Maintainability

- Code-split `mental_health_admin` routes (`React.lazy`) to reduce `2.15 MB` bundle.
- Replace sync LLM SDK calls (`llm_manager.py:43`, `llm_service.py:60`) with async clients / `asyncio.to_thread` + prompt delimiters.
- Switch `rate_limiter.py` to Redis storage + `X-Forwarded-For`.
- Clean up `app/main.py` duplicate registrations, `mental_health_flutter` `142` analyzer warnings, and root Python clutter.
- Add `sitemap.ts`, `robots.ts`, `openGraph` metadata, `next/image`, and `error.tsx` to `nivara_web`.

## P3 — Optional Enhancements & Future Features

- Build out Flutter Community, Mood Tracking, Rewards, Referrals, and Provider Schedule backend integrations.
- Replace Website ComingSoon pages (`/courses`, `/communities`, `/research`, `/partners`, `/case-studies`) with live CMS data.
- Integrate `/api/founder-os/metrics` + live Socket.IO charts in `mental_health_founder_app`.
