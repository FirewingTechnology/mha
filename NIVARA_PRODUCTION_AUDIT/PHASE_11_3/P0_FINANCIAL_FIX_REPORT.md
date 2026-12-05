# PHASE 11.3 — P0 FINANCIAL FIX REPORT

## 1. Root Cause Fixed
`live_session_routes.py` had two hold-creation paths:
- `/api/live_sessions/start` called `create_wallet_hold`, which **debited** the reserved amount immediately.
- `/api/live_sessions/accept` inserted an authorization record in `wallet_holds` **without** debiting upfront.
However, `finalize_consultation_session` unconditionally executed `update_wallet_balance(user_id, -deductible_inr)` and never called `commit_wallet_hold` or `release_wallet_hold`, creating a double-debit risk for `/start` holds.

## 2. Implemented Remediation
- `wallet_service.py`: `create_wallet_hold` now stamps `"debitedUpfront": True` on `wallet_holds`.
- `live_session_routes.py`: `finalize_consultation_session` inspects `hold_doc.get("debitedUpfront")`:
  - If `True` and `gross_inr > 0`: reconciles via `commit_wallet_hold(hold_id, gross_inr, ...)` (refunding excess or deducting only extra cost, never double-debiting).
  - If `True` and `gross_inr == 0`: releases full hold via `release_wallet_hold(hold_id, ...)`.
  - If `False`/absent: atomically transitions `wallet_holds` (`find_one_and_update` on `status == "active"`) and debits once via `update_wallet_balance`.

## 3. Regression Verification
Verified in `tests/test_phase11_3_p0_p1_remediation.py` (mocked async DB):
- `test_upfront_hold_finalization_no_double_debit_and_release_on_zero` — PASSED
- `test_duplicate_and_concurrent_finalization_is_idempotent` — PASSED (`asyncio.gather` confirms only 1 atomic claim settles)
