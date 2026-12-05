# 15 — Priority Bugs & Risks Register

**Audit Date:** 2026-12-05

---

## P0 — Critical Security, Data Integrity & Financial Blockers

1. **Unauthenticated Appointment Reschedule & Delete (`mental_health_backend/app/services/appointment_routes.py:838-897`)** — `# current_user` commented out.
2. **Negative-Amount Infinite Money Glitch & IDOR in Wallet Holds (`mental_health_backend/app/services/wallet_hold_routes.py:11-120`)** — negative `amount` credits wallet; `release_funds`/`consume_funds` lack ownership & atomic checks.
3. **Settlement Payout Recorded as Credit in Ledger (`mental_health_backend/app/services/settlement_routes.py:105-120`)** — `toUserId: professionalId` inflates `get_wallet_balance()` after payout; race condition on `pending`.
4. **Razorpay Double-Credit & Unauthorized Self-Refund (`mental_health_backend/app/services/payment_hardened_routes.py:483-707`)** — callback idempotency ignores `razorpay_payment_id`; `update_wallet_balance` outside Mongo transaction; `initiate_refund` permits self-refunds and cross-user refunds by non-`"user"` roles.
5. **Inverse Sync Writes to `wallets` Instead of `wallet` (`mental_health_backend/app/db/dual_write/inverse_sync_manager.py:127`)** — breaks PostgreSQL-to-MongoDB rollback parity.
6. **Unauthenticated Debug & Profile-Overwrite Endpoints (`google_route.py:427-442+`, `wallet_routes.py:62-72`, `ai_consultation_routes.py:83-93`)**.
7. **Founder App In-Memory Token Storage, Missing Role Check & Missing Release `INTERNET` Permission (`mental_health_founder_app`)**.

## P1 — Core User Journey & Functional Blockers

1. **ZegoCloud Audio/Video Unimplemented (`mental_health_flutter`)** — core telehealth call feature non-functional.
2. **Legacy 80/20 Float Split in `ping_engine.py:96-99` (`app/main.py:238`, `live_session_routes.py:385`)** + uncollected shortfall loss in `live_session_routes.py:823-864`.
3. **`wallet_service.py` Missing `logger` Import (`NameError`) & Lockless Fallback (`L136-141,198,238`)**.
4. **Revoked Sessions Not Rejected & Refresh Expiry Unchecked (`auth_guard.py:64-120`)** + spoofable `X-Tenant-ID` (`tenant_middleware.py:9-35`) + inconsistent `isApproved` gate (`approval_middleware.py`).
5. **Outbox Drops Unhandled Events & Crashes Stick in `PROCESSING` (`mongo_outbox_worker.py:139-141`, `outbox_manager.py:117-179`)**.
6. **Flutter Onboarding & Routing Bugs:** `SplashScreen` routes pros to `admin`; `PatientRegisterScreen`/`ProfessionalRegisterScreen` drop Step 2/3 data; `ApiClient._refreshToken` posts to `/token/refresh` vs `AppConfig` `/refresh-token`; missing Android/iOS camera/mic permissions; `usesCleartextTraffic="true"`.
7. **Website Broken Links, Static `/experts/[id]`, Unwired `/contact`, 74 ESLint Errors (`nivara_web`)**.
8. **Admin Unwired Forms (`BroadcastCenter`, `RoleManagement`, `ContentHub`), Missing Pagination Controls (`RefundsManager`, `SafetyCenter`, `AuditLogsViewer`), No Client RBAC (`mental_health_admin`)**.
