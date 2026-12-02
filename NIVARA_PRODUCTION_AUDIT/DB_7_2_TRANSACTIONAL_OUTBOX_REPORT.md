# NIVARA — PHASE DB-7.2
# TRANSACTIONAL OUTBOX & INVERSE SYNCHRONIZATION REPORT

**Repository:** `D:\mha\mha\`  
**Branch:** `remediation/p0-blockers`  
**Commit:** `600a567e263e81c3e9445998ed6b46983530c5ca`  
**Blocker Remediated:** BLOCKER-02 (P0 Critical)  
**Date:** November 23, 2026  

---

## 1. PROBLEM STATEMENT & DB-7.1 AUDIT FINDINGS

The DB-7.1 Independent Audit identified that:
1. `inverse_sync_manager.py` was unreferenced across the codebase and relied on an in-memory `asyncio.Queue`.
2. There was no transactional outbox table in PostgreSQL migrations (`0001` through `0004`).
3. An unhandled process termination, crash, or OOM kill would drop all in-flight events, causing permanent divergence between PostgreSQL and MongoDB.
4. The DB-7 claim of $\text{RPO} = 0$ was technically invalid under crash conditions.

---

## 2. REMEDIATION IMPLEMENTATION DETAILS

### 2.1 Forward Alembic Migration (`0005_transactional_outbox.py`)
* **Migration ID**: `0005_transactional_outbox`
* **Revises**: `0004_appointments_consultations`
* **Table Created**: `outbox_events`
  - `id`: UUID (Primary Key, random UUIDv4)
  - `event_type`: String(64) — e.g., `appointment.created`, `wallet.credit`, `session.completed`
  - `aggregate_type`: String(64) — e.g., `appointment`, `wallet`, `consultation_session`
  - `aggregate_id`: String(64)
  - `payload`: Text (clean JSON string representation)
  - `schema_version`: Integer (default 1)
  - `status`: String(32) (default `'PENDING'`; states: `PENDING`, `PROCESSING`, `PROCESSED`, `FAILED`, `DEAD_LETTER`)
  - `attempt_count`: Integer (default 0)
  - `next_retry_at`: DateTime(timezone=True), nullable
  - `last_error`: Text, nullable
  - `idempotency_key`: String(128), nullable
  - `correlation_id`: String(128), nullable
  - `created_at`: DateTime(timezone=True), default `now()`
  - `processed_at`: DateTime(timezone=True), nullable
* **Indexes**:
  - `ix_outbox_events_status_retry`: `(status, next_retry_at)`
  - `ix_outbox_events_aggregate`: `(aggregate_type, aggregate_id)`
  - `ix_outbox_events_idempotency_key`: `(idempotency_key)`
  - `ix_outbox_events_created_at`: `(created_at)`

### 2.2 SQLAlchemy Declarative Model (`OutboxEvent`)
* **Location**: `app/db/postgres/models/outbox.py`
* **Registry Export**: Registered in `app/db/postgres/models/__init__.py`.

### 2.3 Outbox Repository (`OutboxRepository`)
* **Location**: `app/db/postgres/repositories/outbox_repository.py`
* **Capabilities**:
  - `enqueue_event`: Enqueues the event within the caller's active database transaction (`session.flush()`), guaranteeing that if the business transaction rolls back, the outbox event is also discarded.
  - `fetch_pending_events`: Queries pending and retry-ready events using `SELECT ... FOR UPDATE SKIP LOCKED` on PostgreSQL, preventing lock contention across concurrent workers.
  - `mark_processed`: Atomically marks events `PROCESSED` with a timestamp.
  - `mark_failed`: Increments `attempt_count`, logs `last_error`, applies bounded exponential backoff ($\min(300, 2^{\text{attempt\_count}})$ seconds), and moves events exceeding `max_retries` (default 5) to `DEAD_LETTER`.
  - `replay_dead_letter`: Administrative function to safely re-enqueue failed events.

### 2.4 Resilient Outbox Worker (`OutboxWorker`)
* **Location**: `app/db/dual_write/outbox_worker.py`
* **Capabilities**:
  - Fetches pending events in batches.
  - Deserializes payload and idempotently invokes `InverseSyncManager` methods (`sync_user_to_mongo`, `sync_appointment_to_mongo`, `sync_consultation_to_mongo`, `sync_wallet_transaction_to_mongo`).
  - Handles malformed payloads, network drops, and destination database failures safely.

---

## 3. DELIVERY SEMANTICS & GUARANTEES

* **Delivery Model**: **At-least-once delivery with idempotent consumers**.
* **Database Boundary**: Event creation is strictly atomic with the PostgreSQL business mutation within the same `AsyncSession` transaction.
* **Failure Recovery**: Pending and failed events persist on disk in the `outbox_events` table and survive complete container restarts.
* **RPO/RTO Clarification**: The system provides **durable at-least-once asynchronous replication**. Claims of $\text{RPO} = 0$ are formally disclaimed for asynchronous replication; measured recovery is bounded by worker polling intervals and persistent retry policies.

---

## 4. AUTOMATED TEST EVIDENCE

Tests executed in `tests/test_outbox_worker.py`:

| Test Name | Scenario Tested | Result |
| :--- | :--- | :--- |
| `test_outbox_atomicity_commit_and_rollback` | Verifies outbox events commit with business transaction and are dropped on rollback | **PASS** |
| `test_outbox_worker_processes_pending_events` | Verifies worker pulls pending events, dispatches to sync manager, and marks PROCESSED | **PASS** |
| `test_outbox_worker_retry_backoff_and_dead_letter` | Verifies retry increment, exponential backoff, DEAD_LETTER transition, and replay | **PASS** |

**Execution Result**: 3 passed in 1.45s.

---

## 5. STATUS & CONCLUSION

* **Blocker Status**: **VERIFIED REMEDIATED**
* **Persistence Guarantee**: Durable database-backed outbox replaces all in-memory transient queues.
