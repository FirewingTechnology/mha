# PHASE 8 — OUTBOX RELIABILITY REPORT

**Subsystems:** `app/db/mongo_outbox/`, `app/db/etl/reconcile_financial_ledger.py`  
**Date:** 2026-12-02  

---

## 1. Failure-Injection & Worker Verification

- **Test Command:** `pytest tests/test_mongo_outbox_durability.py tests/test_outbox_worker.py tests/test_audit_failure_injection.py -v`
- **Test Result:** **16 / 16 PASSED** (0 failed, 0 skipped).
- **Live PostgreSQL 18.7 Verification:**
  - `test_pg_for_update_skip_locked_outbox` — **PASSED** (`FOR UPDATE SKIP LOCKED` verified on Render PG 18.7).
  - `reconcile_financial_ledger` (`dry_run=True`) — **PASSED** (`116` wallets audited, `0` lagging wallets, `discrepancy_paise: 0`, `reconciled: true`).

## 2. Outbox Telemetry & Limitations

- **Worker Lifecycle:** `MongoOutboxWorker.run_forever()` handles `SIGINT`/`SIGTERM` graceful shutdown.
- **Retry & Dead-Letter:** Bounded exponential backoff ($2^{\text{attempt}}$s), `DEAD_LETTER` transition after max retries, and `replay_dead_letter_events()` verified.
- **Staging Metrics (Observed in Dev/Test):** Pending = `0`, Retries = `0`, Failures = `0`, Replication lag = `0` paise after backfill.
- **Limitation:** `nivara-outbox-worker` is not yet running continuously in Render cloud; true RPO=0 across MongoDB/PostgreSQL requires MongoDB replica-set `ClientSession` wrapping at enqueue sites plus live cloud worker monitoring.
