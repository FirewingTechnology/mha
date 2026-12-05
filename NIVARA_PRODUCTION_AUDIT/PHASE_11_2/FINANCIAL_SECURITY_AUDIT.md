# PHASE 11.2 — FINANCIAL & SECURITY AUDIT

## 1. Backend Financial & Security Controls (Verified via Code + Mocked `pytest`)
- **Integer Paise & 85/15 Policy**: `wallet_service.py`, `ping_engine.py`, `counselor_earning.py`, `doctor_earning.py`, and `live_session_routes.py:801` use integer paise and 85/15 split (`professional + commission == gross`).
- **Atomic Wallet & Redis Fail-Closed**: `update_wallet_balance` fails closed on Redis lock failure and uses atomic conditional DB updates.
- **Razorpay & Refunds**: `payment_hardened_routes.py` enforces HMAC signature validation, `idempotency_key` deduplication, atomic state transitions, and admin-only refund authorization.
- **Auth, Approval & Rate Limiting**: `auth_guard.py` rejects revoked sessions & spoofed tenant headers; `approval_middleware.py` enforces `isApproved is True`; `slowapi` rate limiter is active.
- **Database Authority**: Production `DATABASE_AUTHORITY` remains `MONGODB_PRIMARY`.

## 2. Backend Financial Defect Discovered in Phase 11.2
- **Potential Double-Debit on `/api/live_sessions/start` Holds**:
  - `live_session_routes.py:188` (`/start`) calls `create_wallet_hold` (`wallet_service.py:363-377`), which immediately debits `reserved_amount` via `update_wallet_balance(user_id, -amount)`.
  - While `ping_engine.terminate_session` (`L90-94`) reconciles via `commit_wallet_hold`, `live_session_routes.finalize_consultation_session` (`L827-835, 867-871`) directly calls `update_wallet_balance(user_id, -deductible_inr)` and only sets `wallet_holds.status = "settled"` without accounting for the hold already deducted at `/start`. *(Note: `/request` + `/accept` sessions at `L1325` insert directly into `wallet_holds` without debiting at start, so they only debit once at finalize.)*
- **`wallet_hold_routes.py` Prefix**: Mounted at `/wallet/holds` (missing `/api` prefix).

## 3. Flutter Financial & Security Discrepancies
1. **Razorpay Wallet Verify Missing `idempotency_key` (P0)**: `PaymentsRepositoryImpl.verifyCallback` & `WalletRepositoryImpl.verifyTopUp` omit required `idempotency_key`, breaking wallet top-up completion (`422`).
2. **Float Truncation in Razorpay Checkout (P1)**: `PaymentsController.initiateTopup` (`L70`) passes `(amount * 100).toInt()` instead of server-returned `orderData['amount']` (paise).
3. **Quick Top-Up in Live Chat Skips Checkout (P1)**: `ChatDetailScreen._openQuickTopUpModal` (`L586-592`) calls `create-order` and `fetchAll()` without launching Razorpay or calling `verify-callback`.
4. **Countdown Zero Ignored (P2)**: `ChatDetailScreen:194` (`if (remSec > 0)`) ignores `remSec == 0` when balance drops below 1 minute.
5. **Hardcoded Admin Bypass in Binary (P1)**: `lib/services/auth_service.dart:41-58` contains `admin@mentalhealth.app` / `Admin@123456` hardcoded bypass (unused by active Riverpod `UniversalLoginScreen`, but compiled into app).
6. **Provider Withdrawal Unimplemented (P1)**: `ProviderEarningsScreen` `'Withdraw'` button (`L456-465`) is a fake SnackBar (never calls `/api/settlements/request`).
7. **Legacy `PaymentService` Hardcoded Key**: `payment_service.dart:77` hardcodes Razorpay test key `rzp_test_1DP5mmOlF5G5ag`.
