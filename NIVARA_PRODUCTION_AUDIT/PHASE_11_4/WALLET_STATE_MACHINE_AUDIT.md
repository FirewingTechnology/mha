# PHASE 11.4 — WALLET STATE MACHINE AUDIT

## 1. Audited Files
- `mental_health_backend/app/services/wallet_service.py` (`L363-408`)
- `mental_health_backend/app/services/live_session_routes.py` (`L188, L755-885, L1284-1388`)

## 2. Hold Lifecycle State-Transition Table

| Origin Path | Initial Hold State | Upfront Debit? | Finalization / Cancel Trigger | Transition (`wallet_holds.status`) | Wallet Balance Effect | Idempotency Guard |
|---|---|---|---|---|---|---|
| `/api/live_sessions/start` (`L188`) | `active` (`debitedUpfront: True`) | **Yes** (`-reserved_amount`) | `finalize_consultation_session` (`gross_inr > 0`) | `active` → `committed` (`find_one_and_update`) | `commit_wallet_hold`: refunds `reserved - actual` if `> 0`, or debits `actual - reserved` if `< 0` | Atomic `status: "active"` claim; repeated calls are no-ops |
| `/api/live_sessions/start` (`L188`) | `active` (`debitedUpfront: True`) | **Yes** (`-reserved_amount`) | `finalize_consultation_session` (`gross_inr == 0` / cancelled) | `active` → `released` (`find_one_and_update`) | `release_wallet_hold`: credits `+reserved_amount` | Atomic `status: "active"` claim; repeated calls are no-ops |
| `/api/live_sessions/accept` (`L1382`) | `active` (no `debitedUpfront`) | **No** (authorization record only) | `finalize_consultation_session` (`gross_inr > 0`) | `active` → `settled` (`find_one_and_update`) | Debits `-deductible_inr` once (`min(balance, gross_inr)`) | Atomic `live_sessions` `find_one_and_update` + `wallet_holds` `status: "active"` |
| `/api/live_sessions/cancel` (`L1284`) | `PENDING` request | **No** | Patient cancels before accept | `PENDING` → `CANCELLED` (releases hold if present) | No debit (or refunds if hold existed) | Atomic `find_one_and_update` on `PENDING` statuses |

## 3. Observations & Edge Cases
- **Double-debit prevention**: Verified. Upfront holds (`debitedUpfront: True`) reconcile solely via `commit_wallet_hold` / `release_wallet_hold` and never re-enter `update_wallet_balance(user_id, -deductible_inr)`.
- **Concurrent / Repeated finalization**: `live_session_routes.py` claims the session atomically via `find_one_and_update` before debiting/crediting, and `wallet_holds` transitions atomically on `status == "active"`.
- **Minor arithmetic note**: `live_session_routes.py:1363` still uses `int(rate * 100)` instead of `int(round(rate * 100))` during `/accept` snapshot.
