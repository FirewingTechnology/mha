# Phase 10 — Refund Authorization (Stage 3)

**File Modified:** `mental_health_backend/app/services/payment_hardened_routes.py` (`initiate_refund`)

## Changes Implemented

1. **Strict Admin-Only Authorization:**
   - Replaced `if role == "user" and payment_record.get("user_id") != user_id` with `if role not in ("admin", "super_admin", "founder"): raise HTTPException(403, ...)`, blocking patient self-refunds and cross-user refunds by non-admin roles.
2. **Duplicate & State Guards:**
   - Rejects payments already in `refunded` / `refund_pending` state or with an existing `refund_id` (`409 Conflict`).
   - Validates `body.amount > 0` and `<= payment_record["amount_paise"]`.
   - Atomically sets `status: "refund_pending"` before calling Razorpay `rzp.payment.refund`, and reverts to prior status if Razorpay fails.

## Verification
- `test_refund_rejects_non_admin_and_duplicate_refund` + `test_duplicate_refund`: **PASSED**
