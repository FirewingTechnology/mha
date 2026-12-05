# Phase 10 — Baseline and Verified Findings

**Date:** 2026-12-05  
**Repository:** `D:\mha\mha\`  
**Actual Git Branch & HEAD:** `main` / `stage` at `a840aac` (`upstream`: `https://github.com/FirewingTechnology/mha.git`)  
**Note on Branch:** `remediation/p0-blockers` was previously fast-forward merged into `main` & `stage` and deleted per owner request. All Phase 8, 9, and 9.1 changes are preserved.

---

## Stage 0 Verification Summary

All P0 backend findings from `NIVARA_PRODUCTION_AUDIT/MASTER_CODE_AUDIT/` were independently verified in source before editing:

1. **Wallet Holds (`app/services/wallet_hold_routes.py:11-120`):** `reserve_funds` lacked `amount > 0` validation (negative amount credited wallet); `release_funds` and `consume_funds` lacked ownership checks and atomic state transitions.
2. **Wallet Service (`app/services/wallet_service.py:136-141,198,238,328-362`):** Referenced undefined `logger`; fell back to lockless execution when Redis lock acquisition failed; `release_wallet_hold` / `commit_wallet_hold` were non-atomic.
3. **Razorpay Callback & Webhook (`app/services/payment_hardened_routes.py:483-566,713-867`):** `verify_wallet_payment_callback` checked `idempotency_key` only (not `razorpay_payment_id`) and lacked atomic order claiming; webhook fell back to `RAZORPAY_KEY_SECRET` and lacked order amount/atomic claim checks.
4. **Refund Authorization (`app/services/payment_hardened_routes.py:591-707`):** Allowed user self-refunds and cross-user refunds by non-`"user"` roles, and did not check prior `refunded` status atomically.
5. **Appointment Access Control (`app/services/appointment_routes.py:388-418,789-897`):** `reschedule_appointment` and `delete_appointment` had `current_user` commented out; `get_appointment_by_id` and `update_status` lacked participant ownership checks.
6. **Settlement Ledger (`app/services/settlement_routes.py:86-133`):** `admin_approve_settlement` recorded payout with `fromUserId="ADMIN_SYSTEM", toUserId=professionalId` (counted as a credit by `get_wallet_balance()`) and lacked atomic pending claim / conditional wallet debit.
7. **Unauthenticated Debug & Profile Endpoints (`google_route.py:427-442+`, `wallet_routes.py:62-72`, `ai_consultation_routes.py:83-93`):** Exposed unauthenticated state wipe, arbitrary profile overwrite, call lookup, and consultation summary access.
8. **Session & Tenant Security (`auth_guard.py:64-120`, `tenant_middleware.py:9-35`):** Revoked sessions (`active_session is None`) were not rejected; refresh token `exp` was unchecked; `X-Tenant-ID` header was blindly trusted.
9. **Inverse Sync & Outbox (`inverse_sync_manager.py:127`, `mongo_outbox_worker.py:139-141`, `outbox_manager.py:117-179`):** Wrote to `db["wallets"]` instead of `db["wallet"]`; unsupported events silently returned `True`; crashed `PROCESSING` events were never re-claimed.
