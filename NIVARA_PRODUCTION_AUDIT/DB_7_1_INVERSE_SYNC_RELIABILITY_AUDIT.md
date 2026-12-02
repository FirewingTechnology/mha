# NIVARA — PHASE DB-7.1: INVERSE SYNC RELIABILITY AUDIT
## Forensic Audit of PostgreSQL-to-MongoDB Replication & Outbox Mechanism

**Repository:** `D:\mha\mha\`  
**Branch:** `remediation/p0-blockers`  
**Audit Date:** 2026-11-23  
**Auditor Roles:** Senior Distributed Systems Architect, Lead Database Reliability Engineer

---

### 1. Executive Summary & Zero-Data-Loss Claim Rejection

> [!CAUTION]
> **EXPLICIT CLAIM REJECTION: ZERO DATA LOSS (RPO=0) IS NOT GUARANTEED**  
> The claim in Phase DB-7 that "Inverse synchronization provides zero data loss upon rollback" is **TECHNICALLY REJECTED**.  
> The current inverse synchronization mechanism (`InverseSyncManager`) relies on **best-effort in-memory execution** without a durable transactional outbox, without change-data-capture (CDC), without dead-letter queuing, and without crash-recovery replay capabilities.

---

### 2. Architectural Deficiencies in `InverseSyncManager`

Inspection of `app/db/dual_write/inverse_sync_manager.py` reveals the following architectural gaps:

#### 2.1 Absence of Transactional Outbox
- **Finding**: In an authoritative relational architecture, an event must be committed to an `outbox_events` table **inside the identical ACID transaction** as the business mutation.
- **Evidence**:
  - Review of Alembic migrations (`0001` through `0004`): **Zero outbox tables exist**.
  - `InverseSyncManager` executes independent, non-transactional `await col.update_one(...)` calls against MongoDB after the PostgreSQL transaction has already finished.

#### 2.2 Crash-Failure Sequence Analysis
Consider the mandatory failure sequence test:
```
Step 1: PostgreSQL transaction commits an authoritative payment or appointment.
Step 2: Server loses power / OS kills container / worker terminates before MongoDB write occurs.
Step 3: Application process restarts.
Step 4: Synchronization resumes? --> NO RESUMPTION MECHANISM EXISTS.
Step 5: MongoDB receives missing event? --> EVENT IS PERMANENTLY LOST IN MONGODB.
Step 6: Discrepancy confirmed.
```
- **Consequence**: The event exists exclusively in PostgreSQL. If an emergency rollback to MongoDB occurs subsequently, that transaction/booking is **completely missing in MongoDB**.

#### 2.3 Gaps Inventory

| Capability | Current Implementation Status | Production Standard Requirement | Risk Level |
|---|---|---|---|
| **Durable Event Storage** | None (in-memory arguments only) | `outbox_events` table in PostgreSQL | **CRITICAL** |
| **Transaction Atomicity** | Unlinked (two independent steps) | Same ACID transaction boundary | **CRITICAL** |
| **Retry & Backoff** | None (`try/except` catches and discards) | Exponential backoff worker (3–5 retries) | **HIGH** |
| **Dead-Letter Queue (DLQ)** | None (logged as warning only) | Dead-letter table or alerting queue | **HIGH** |
| **Replay & Resumption** | None (no event store to replay from) | Sequential outbox processor replay | **HIGH** |
| **Sync Ordering** | Unordered (concurrent background tasks) | Monotonic sequence number per entity | **MEDIUM** |
| **Replication Lag Monitor** | None | Prometheus gauge tracking outbox age | **MEDIUM** |

---

### 3. Route Handler Wiring Inspection

Search across all backend route handlers (`patient_route.py`, `doctor_routes.py`, `appointment_routes.py`, `live_session_routes.py`, `wallet_routes.py`, `payment_hardened_routes.py`) shows:
- **`inverse_sync_manager` is imported in ZERO route handlers**.
- **`inverse_sync_manager` is imported in ZERO PostgreSQL repositories**.
- The only place `inverse_sync_manager` was executed in Phase DB-7 was inside `tests/test_postgres_pilot_cutover.py` under artificial test fixtures!

---

### 4. Required Corrective Action

To achieve genuine RPO=0 zero-data-loss rollback capability before authoritative cutover:
1. **Create Alembic Migration `0005_transactional_outbox.py`**:
   Table `outbox_events`:
   - `id`: UUID PK
   - `aggregate_type`: VARCHAR(32) (`USER`, `WALLET`, `APPOINTMENT`, `SESSION`)
   - `aggregate_id`: VARCHAR(64)
   - `event_type`: VARCHAR(64) (`USER_CREATED`, `BALANCE_UPDATED`, etc.)
   - `payload`: JSONB NOT NULL
   - `status`: VARCHAR(16) (`PENDING`, `PROCESSED`, `FAILED`)
   - `retry_count`: INT DEFAULT 0
   - `created_at`: TIMESTAMPTZ
   - `processed_at`: TIMESTAMPTZ NULLABLE
2. **Commit outbox row within every repository write**.
3. **Deploy a dedicated outbox poller / CDC worker** that reads `PENDING` outbox records and idempotently pushes them to MongoDB.
