# 07 — Database & Financial Integrity Audit

**Audit Date:** 2026-12-05  
**Scope:** PostgreSQL, MongoDB, Redis, Outbox, Wallets, Razorpay, 85/15 Settlement, Reconciliation

---

## 1. Hybrid Database State

- **Runtime Authority:** `DATABASE_AUTHORITY=MONGODB_PRIMARY` (`SHADOW_DUAL_WRITE`, `postgres_authoritative: false` confirmed on live staging `/health`).
- **Alembic Migrations:** 6 migrations (`0001_foundation` through `0006_slot_unique_constraint`) applied cleanly on staging PostgreSQL 16.
- **Defects Identified:**
  1. **[Critical] Wrong Mongo Collection in Inverse Sync (`app/db/dual_write/inverse_sync_manager.py:127`):** Writes to `db["wallets"]` instead of `db["wallet"]`.
  2. **[High] Outbox Drops Unhandled Events & Crashes Leave `PROCESSING` Stuck (`mongo_outbox_worker.py:139-141`, `outbox_manager.py:117-179`).**
  3. **[Medium] `wallet_service.update_wallet_balance` (`wallet_service.py:109-239`)** does not route writes to PostgreSQL as primary when `POSTGRES_AUTHORITATIVE` is enabled.
  4. **[Medium] Slot Collision Index (`appointments.py:122-130`)** only checks exact `start_time` string equality.

---

## 2. Financial Integrity Findings (Critical / High)

| # | Severity | Issue | File & Lines | Financial Impact |
|---|---|---|---|---|
| 1 | **Critical** | Negative `amount` in `reserve_funds` credits caller's wallet; `release_funds`/`consume_funds` lack ownership & atomic checks | `app/services/wallet_hold_routes.py:11-120` | Infinite money glitch + cross-user hold manipulation |
| 2 | **Critical** | `admin_approve_settlement` records payout as `fromUserId: ADMIN_SYSTEM, toUserId: professionalId` | `app/services/settlement_routes.py:105-120` | `get_wallet_balance()` counts payout as **credit**, inflating balance; race condition on `status == "pending"` |
| 3 | **Critical** | `verify_wallet_payment_callback` checks `idempotency_key` only (not `razorpay_payment_id`); `update_wallet_balance` outside Mongo transaction | `app/services/payment_hardened_routes.py:483-566` | Double-credit via replay with different `idempotency_key` or webhook race |
| 4 | **Critical** | `initiate_refund` allows patient self-refunds and cross-user refunds by non-`"user"` roles without checking prior `refunded` status or updating `wallet`/PG | `app/services/payment_hardened_routes.py:591-707` | Unauthorized Razorpay refunds & ledger drift |
| 5 | **High** | `ping_engine.py` uses `total_cost * 0.8` (80/20 float) on startup & `force_end_session` | `app/services/ping_engine.py:96-99`, `app/main.py:238`, `live_session_routes.py:385` | Violates 85/15 integer-paise policy & skips PG sync |
| 6 | **High** | `live_session_routes.py` caps patient debit at `min(user_balance, gross_inr)` while crediting expert 85% of `gross_inr` | `app/services/live_session_routes.py:823-864` | Uncollected platform loss on balance shortfalls |
| 7 | **High** | `logger` undefined in `wallet_service.py` + lockless fallback when Redis lock fails | `app/services/wallet_service.py:136-141,198,238` | `NameError` on fallback + concurrent double-spend |
| 8 | **High** | Float truncation `int(float(...) * 100)` without `round()` | `payment_hardened_routes.py:99,108,114,407`, `live_session_routes.py:535,801,1163,1306` | 1-paise IEEE-754 rounding drift |
