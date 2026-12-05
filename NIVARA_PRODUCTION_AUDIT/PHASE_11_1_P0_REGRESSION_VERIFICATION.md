# PHASE 11.1 — P0 & P1 REGRESSION VERIFICATION

## 1. Targeted Backend P0 + P1 Regression Suite
- **Command**: `python -m pytest tests/test_phase10_p0_remediation.py tests/test_phase11_p1_remediation.py -v -rs`
- **Database Engine Used**: Mocked async repositories (`unittest.mock.AsyncMock` / `MagicMock`) via FastAPI `TestClient` (not live MongoDB or live PostgreSQL).
- **Result**: **13 passed, 0 failed, 0 skipped, 6 warnings in 16.53s** (exit `0`).
  - `test_validate_monetary_amount_rejects_invalid_inputs` — PASSED
  - `test_update_wallet_balance_fails_closed_on_redis_lock_failure` — PASSED
  - `test_wallet_hold_rejects_negative_amount_and_idor` — PASSED
  - `test_wallet_hold_prevents_double_release` — PASSED
  - `test_refund_rejects_non_admin_and_duplicate_refund` — PASSED
  - `test_appointment_reschedule_and_delete_require_auth_and_ownership` — PASSED
  - `test_settlement_approve_records_debit_direction_and_prevents_double_approval` — PASSED
  - `test_debug_profile_call_summary_require_auth_and_ownership` — PASSED
  - `test_auth_guard_rejects_revoked_session_and_spoofed_tenant` — PASSED
  - `test_inverse_sync_uses_singular_wallet_and_outbox_recovers_stale` — PASSED
  - `test_ping_engine_uses_85_15_integer_paise_split` — PASSED
  - `test_approval_middleware_denies_unapproved_and_missing_flag` — PASSED
  - `test_availability_and_zego_meet_block_unapproved_professionals` — PASSED

## 2. Full Backend Suite & Cross-App Verification (Phase 11 Stage 6)
- `mental_health_backend/`: `138 passed, 4 skipped` (exit `0`; 4 tests skipped where external `LIVE_POSTGRES_URL` is absent).
- `mental_health_founder_app/`: `10 passed, 0 failed` (`flutter test --no-pub`), `0` analyzer errors.
- `mental_health_flutter/`: `20 passed, 0 failed` (`flutter test --no-pub`), `0` analyzer errors (2 pre-existing `unused_import` warnings in `app_config.dart`). Physical-device Zego & permission testing: **NOT EXECUTED**.
- `mental_health_admin/`: `npm run lint` (`0` errors), `npm run build` (exit `0`), `npm test` (`3 passed`).
- `nivara_web/`: `tsc --noEmit` (`0` errors), `npm run lint` (`0` errors), `npm run build` (`44` routes built, exit `0`).
