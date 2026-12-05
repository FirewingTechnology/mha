# Phase 10 — Wallet Security Remediation (Stage 1)

**Files Modified:**
- `mental_health_backend/app/services/wallet_service.py`
- `mental_health_backend/app/services/wallet_hold_routes.py`

## Changes Implemented

1. **Strict Monetary Validation (`wallet_service.py:validate_monetary_amount`):**
   - Rejects `bool`, non-numeric, `NaN`, `Inf`, `<= 0` (when `allow_zero=False`), `> 10_000_000` INR, and sub-paise precision drift (`> 1e-4`), normalizing all ledger entries to exact integer paise (`amountPaise`).
2. **Fail-Closed Locking & Logger Fix (`wallet_service.py:update_wallet_balance`):**
   - Imported `logging` and defined `logger = logging.getLogger("mha-backend")` (eliminating `NameError` at lines 198 & 238).
   - When Redis is present and lock acquisition fails or times out, `update_wallet_balance` raises `RuntimeError` instead of falling back to lockless execution. In `production`/`staging`, missing Redis also fails closed. Per-user `asyncio.Lock` serializes local in-process coroutines.
3. **Atomic Hold Lifecycle (`wallet_service.py` & `wallet_hold_routes.py`):**
   - `reserve_funds` enforces `validate_monetary_amount(amount, allow_zero=False)`.
   - `release_funds` and `consume_funds` enforce `_ensure_hold_access` (owner or `admin`, `403` otherwise) and atomic `find_one_and_update(..., {"status": "reserved"})`.
   - `consume_funds` enforces `validate_monetary_amount(actual_amount, allow_zero=True)` and `actual_paise <= reserved_paise`.
   - `release_wallet_hold` and `commit_wallet_hold` in `wallet_service.py` converted to atomic `find_one_and_update`.

## Verification
- `test_validate_monetary_amount_rejects_invalid_inputs`: **PASSED**
- `test_update_wallet_balance_fails_closed_on_redis_lock_failure`: **PASSED**
- `test_wallet_hold_rejects_negative_amount_and_idor`: **PASSED**
- `test_wallet_hold_prevents_double_release`: **PASSED**
