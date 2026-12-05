# 02 — Backend Complete Code Audit (`mental_health_backend/`)

**Audit Date:** 2026-12-05  
**Scope:** `D:\mha\mha\mental_health_backend\` (Architecture, APIs, Database, Financial, Clinical, Security, Dead Code)

---

## 1. Architecture Findings

- **[Medium] Duplicate Router & Middleware Registration (`app/main.py`)**:
  - `reset_password_user.router` is imported twice (`reset_password_user` at L44, `change_password_user` at L53) and mounted twice (`app.include_router(...)` at L431 and L439).
  - `app.state.limiter` and `RateLimitExceeded` handler are registered twice (L136–137 and L202, L210).
  - Duplicate imports at L106–111 (`ValidationError`, `RequestValidationError`, `StarletteHTTPException`, `SessionMiddleware`, `os`, `error_response`).
- **[Medium] Duplicate `get_admin_user` Definition (`app/utils/dependencies.py:31-63`)**:
  - Defined at L31–48 and overwritten at L55–63. Active definition at L57 calls `await get_current_user(token)` without passing `request`, causing `AttributeError` at `auth_guard.py:66` if an admin uses `X-Refresh-Token`.
- **[Low] Unmounted Routers & Stray Artifacts**:
  - `app/services/call_service_routes.py`, `login_history_routes.py`, `patient_review_route.py`, `status_routes.py` define `APIRouter(...)` but are not mounted in `app/main.py`.
  - `app/services/video_call_test_payment.html` is a stray HTML artifact inside `app/services/`.

---

## 2. Database & Hybrid Architecture Findings

- **[Critical] Inverse Sync Writes to Wrong Mongo Collection (`app/db/dual_write/inverse_sync_manager.py:127`)**:
  - `sync_wallet_transaction_to_mongo` writes to `db["wallets"]` (plural), whereas `app/database/mongo.py:42` (`wallet_collection = db["wallet"]`) and all services read/write `db["wallet"]` (singular).
- **[High] `MongoOutboxWorker` Drops Unhandled Events & Crashes Leave `PROCESSING` Stuck**:
  - `app/db/mongo_outbox/mongo_outbox_worker.py:139-141`: Only handles `wallet.credit`/`wallet.credited`, `wallet.debit`/`wallet.debited`, and `appointment.created`. All other events hit `else: return True` and are marked `PROCESSED` without syncing.
  - `app/db/mongo_outbox/outbox_manager.py:117-179`: `claim_event` sets `status="PROCESSING"`, while `fetch_pending_events` only queries `PENDING` or `FAILED`. A worker crash mid-batch leaves events permanently stuck in `PROCESSING`.
- **[Medium] `wallet_service.update_wallet_balance` Ignores `POSTGRES_AUTHORITATIVE` (`app/services/wallet_service.py:109-239`)**:
  - Always mutates MongoDB directly even if `CutoverManager` switches to `POSTGRES_PRIMARY`.
- **[Medium] Appointment Slot Unique Index Limitation (`alembic/versions/0006_appointment_slot_unique_constraint.py:13`, `appointments.py:122-130`)**:
  - Revision ID `0006_slot_unique_constraint` differs from filename; partial unique index `uq_active_slot_booking` only enforces exact string equality on `start_time` (`String(16)`).

---

## 3. Financial Logic Findings

- **[Critical] Negative-Amount Infinite Money & IDOR in Wallet Holds (`app/services/wallet_hold_routes.py:11-120`)**:
  - `reserve_funds` (L12–47) lacks `amount > 0` validation; negative `amount` credits the caller's wallet via `update_wallet_balance(user_id, -amount)`.
  - `release_funds` (L50–78) and `consume_funds` (L81–120) lack ownership checks (`hold["userId"]` vs `current_user`), lack atomic `find_one_and_update`, and `consume_funds` lacks `actual_amount >= 0`.
- **[Critical] Settlement Payout Recorded as Credit Instead of Debit (`app/services/settlement_routes.py:105-120`)**:
  - `admin_approve_settlement` decrements `db["wallet"]` (`$inc: {"balance": -settlement["amount"]}`) but inserts `wallet_transactions` with `"fromUserId": "ADMIN_SYSTEM", "toUserId": settlement["professionalId"]`, which `wallet_service.get_wallet_balance` (L95–96) counts as a **credit**! Also lacks atomic `status == "pending"` transition.
- **[Critical] Razorpay Double-Credit & Unauthorized Refunds (`app/services/payment_hardened_routes.py`)**:
  - `verify_wallet_payment_callback` (L483–566) checks idempotency on `body.idempotency_key` only (not `razorpay_payment_id`), and `update_wallet_balance` (L542) runs outside the Mongo transaction session.
  - `handle_razorpay_webhook` (L713–867) falls back to `RAZORPAY_KEY_SECRET` if `RAZORPAY_WEBHOOK_SECRET` is unset (L740), ignores appointment orders, and skips PostgreSQL dual-write.
  - `initiate_refund` (`POST /api/payments/refund`, L591–707) only checks `if role == "user" and payment_record.get("user_id") != user_id` (L632), allowing user self-refunds and cross-user refunds by any non-`"user"` role; does not check `status == "refunded"` first; does not update `wallet` or PostgreSQL.
- **[High] `NameError` on `logger` & Lockless Fallback (`app/services/wallet_service.py:136-141, 198, 238, 328-362`)**:
  - `logger` is used at L198 and L238 without being imported/defined.
  - If Redis lock acquisition fails (L136–141), `lock = None` and execution proceeds unlocked.
- **[High] Legacy 80/20 Float Split Active (`app/services/ping_engine.py:96-99`, `app/main.py:238`, `live_session_routes.py:385`)**:
  - `ping_engine.py` pays experts `total_cost * 0.8` (80/20 float) instead of 85/15 integer paise and bypasses `end_session_atomically` and PostgreSQL sync.
  - `live_session_routes.py:823-864` caps patient debit to `min(user_balance, gross_inr)` while crediting expert 85% of `gross_inr`, creating uncollected platform loss on shortfalls.
- **[Medium] `recharge_wallet` Ignores `X-Idempotency-Key` (`app/services/wallet_routes.py:14-45`)**.

---

## 4. Clinical & Consultation Logic

- **[Critical] Unauthenticated Appointment Reschedule & Delete (`app/services/appointment_routes.py:838-897`)**:
  - `PUT /appointments/{appointment_id}/reschedule` (L842) and `DELETE /appointments/{appointment_id}` (L885) have `current_user` dependency commented out.
  - `get_appointment_by_id` (L388–418) and `update_status` (L790–831) lack ownership checks (IDOR).
- **[High] Inconsistent `isApproved` Enforcement (`app/utils/approval_middleware.py:5-55`)**:
  - Only wired into `counselor_routes.py:493` and `doctor_routes.py:382,643`; missing from `appointment_routes.py`, `prescription_routes.py`, availability routes, and meet routes.
- **[Low] Zego Token Generation (`app/utils/zego_utils.py:25-58`)**:
  - Uses HMAC-SHA256 with `ZEGO_APP_ID` / `ZEGO_SERVER_SECRET`, but uses naive `datetime.utcnow().timestamp()`.
