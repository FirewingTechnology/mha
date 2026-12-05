# Phase 10 — Razorpay Payment Idempotency (Stage 2)

**File Modified:** `mental_health_backend/app/services/payment_hardened_routes.py`

## Changes Implemented

1. **`verify_wallet_payment_callback`:**
   - Idempotency check now queries `$or: [{"idempotency_key": body.idempotency_key}, {"razorpay_payment_id": body.razorpay_payment_id}]`, preventing double-credit if the same `razorpay_payment_id` is replayed with a new `idempotency_key`.
   - Added `order_record.get("status") == "paid"` guard and atomic conditional `update_one` claiming `razorpay_orders` (`status` not in `["paid", "processing_payment"]`), returning `409` on concurrent race.
2. **`handle_razorpay_webhook`:**
   - Removed `RAZORPAY_KEY_SECRET` fallback in `production`/`staging` (requires `RAZORPAY_WEBHOOK_SECRET`).
   - Validates `int(amount_paise) == int(expected_paise)` against `razorpay_orders`.
   - Atomically claims `razorpay_orders` before inserting `db["payments"]`, crediting wallet, and marking `paid`.

## Verification
- Existing `tests/test_payment_hardening.py` (all signature, amount mismatch, ownership, duplicate callback, duplicate webhook, and captured webhook tests): **PASSED**
