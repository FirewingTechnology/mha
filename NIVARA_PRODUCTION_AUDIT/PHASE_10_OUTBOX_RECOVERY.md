# Phase 10 — Inverse Sync & Outbox Recovery (Stage 8)

**Files Modified:**
- `mental_health_backend/app/db/dual_write/inverse_sync_manager.py`
- `mental_health_backend/app/db/mongo_outbox/mongo_outbox_worker.py`
- `mental_health_backend/app/db/mongo_outbox/outbox_manager.py`
- `mental_health_backend/tests/test_postgres_pilot_cutover.py` (updated stale `db["wallets"]` assertion to `db["wallet"]`)

## Changes Implemented

1. **Collection Name Fix (`inverse_sync_manager.py:127`):**
   - Corrected `db["wallets"]` to `db["wallet"]` to match `app/database/mongo.py:42` and all wallet services.
2. **Unsupported Outbox Event Handling (`mongo_outbox_worker.py:139-141`):**
   - `dispatch_event_to_postgres` now logs an error and returns `False` for unsupported event types instead of silently returning `True` and marking them `PROCESSED`.
3. **Stale `PROCESSING` Recovery (`outbox_manager.py:117-180`):**
   - `fetch_pending_events` and `claim_event` now recover events stuck in `PROCESSING` with `claimed_at <= now - 5 minutes`, preventing permanent event loss on worker crashes.

## Verification
- `test_inverse_sync_uses_singular_wallet_and_outbox_recovers_stale`: **PASSED**
- `test_inverse_sync_user_and_wallet` (`test_postgres_pilot_cutover.py`): **PASSED**
