# FINAL OUTBOX AND DATA CONTINUITY AUDIT

**Scope:** `app/db/mongo_outbox/`, `app/db/dual_write/outbox_worker.py`, `app/db/etl/reconcile_financial_ledger.py`  
**Audited Commit:** `f950962`  
**Audit Date:** 2026-12-02  

---

## 1. Verification of Durable Outbox Failure Drills

Executed `pytest tests/test_mongo_outbox_durability.py tests/test_outbox_worker.py tests/test_audit_failure_injection.py -v` (**16 / 16 passed in 2.51s**):

| Failure Drill | Test Evidence | Observed Outcome |
| :--- | :--- | :--- |
| **1. Crash after MongoDB mutation before PG sync** | `test_crash_after_mongo_write_recovers_via_outbox` | Outbox event persisted in `mongo_outbox_events`; worker recovered and restored 50,000p drift to 0p. |
| **2. Worker crash before PG commit** | `test_worker_crash_before_pg_commit_preserves_event` | PG rolled back cleanly; Mongo outbox event stayed unacknowledged (`attempt_count=1`) for retry. |
| **3. Worker crash after PG commit before Mongo ACK** | `test_worker_crash_after_pg_commit_before_mongo_ack_is_idempotent` | Re-delivery after restart did **not** double-credit (`balance_paise` stayed `40000`, single ledger row). |
| **4. Destination outage, backoff & dead-letter** | `test_destination_outage_exponential_backoff_and_dead_letter` | Applied exponential backoff; transitioned to `DEAD_LETTER` after `max_retries=3`; `replay_dead_letter_events()` re-queued to `PENDING`. |
| **5. Clinical data minimization** | `test_clinical_data_minimization` | `reasonForVisit` and `notes` redacted to `[REDACTED_CLINICAL_DATA]`. |
| **6. Outbox PG `FOR UPDATE SKIP LOCKED`** | `test_pg_for_update_skip_locked_outbox` (Render PG 18.7) | Two concurrent workers claimed distinct `OutboxEvent` rows with zero duplicate claims. |
| **7. Financial reconciliation parity** | `reconcile_financial_data` on Render PG 18.7 + MongoDB | `116` wallets audited, `0` lagging wallets, `discrepancy_paise: 0`, `reconciled: true`. |

---

## 2. Explicit Data-Loss & Continuity Limitations

> [!WARNING]
> **Zero-Data-Loss (RPO=0) Limitation Statement:**
> True cross-database RPO=0 without two-phase commit (2PC) is **not** claimed for standalone non-replica-set MongoDB or mocked environments:
> 1. In production MongoDB Atlas (3-node replica set), `MongoOutboxManager.enqueue_event(..., session=session)` supports atomic multi-document transactions when callers pass an active `ClientSession`.
> 2. Currently, `wallet_service.py` and `appointment_routes.py` call `enqueue_event(...)` sequentially after the primary MongoDB write (without wrapping both in a MongoDB `ClientSession` transaction), leaving a narrow crash window between the primary MongoDB write and the `mongo_outbox_events` insert.
> 3. `MongoOutboxWorker` is implemented (`run_forever()`), but is **not yet deployed as a running cloud worker** in Render.

**Audit Verdict:** Outbox recovery, idempotency, retry exhaustion, and dead-letter replay are **verified**. Production data continuity requires deploying `nivara-outbox-worker` and scheduling `nivara-reconcile-ledger`.
