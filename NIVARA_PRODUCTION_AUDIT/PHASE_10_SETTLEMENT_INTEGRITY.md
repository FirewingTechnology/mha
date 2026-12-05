# Phase 10 — Settlement Ledger Integrity (Stage 5)

**File Modified:** `mental_health_backend/app/services/settlement_routes.py` (`admin_approve_settlement`)

## Changes Implemented

1. **Corrected Payout Direction in `wallet_transactions`:**
   - Changed `"fromUserId": "ADMIN_SYSTEM", "toUserId": settlement["professionalId"]` to `"fromUserId": settlement["professionalId"], "toUserId": "ADMIN_SYSTEM"` with `"type": "SETTLEMENT_PAYOUT"`, `"direction": "DEBIT"`, and integer `"amountPaise"`. `wallet_service.get_wallet_balance()` now accurately subtracts payouts instead of crediting them.
2. **Atomic Approval & Conditional Debit:**
   - Atomically claims `settlements_collection` via `find_one_and_update({"_id": obj_id, "status": "pending"}, {"$set": {"status": "processing", ...}})` to prevent concurrent/duplicate payouts.
   - Atomically debits `db["wallet"]` using `find_one_and_update({"userId": ..., "balance": {"$gte": amount_inr}}, {"$inc": {"balance": -amount_inr}})`, reverting settlement status to `"pending"` if balance is insufficient.
3. **85/15 Commission Policy Preserved:** No changes made to the 85/15 settlement split.

## Verification
- `test_settlement_approve_records_debit_direction_and_prevents_double_approval`: **PASSED**
