# NIVARA — PHASE DB-7.2
# PRODUCTION REMEDIATION IMPLEMENTATION PLAN

**Repository:** `D:\mha\mha\`  
**Target Commit:** `600a567e263e81c3e9445998ed6b46983530c5ca`  
**Phase:** DB-7.2  
**Date:** November 23, 2026  

---

## 1. REMEDIATION ARCHITECTURE & STAGING PHASES

The remediation is structured into five distinct engineering modules followed by verification and release gate audits.

```
+-----------------------------------------------------------------------------------------+
|                                    PHASE DB-7.2 ROADMAP                                 |
+-----------------------------------------------------------------------------------------+
|                                                                                         |
|  [STAGE 1] BASELINE INSPECTION & RISK REGISTER                               [COMPLETED] |
|       │                                                                                 |
|       ▼                                                                                 |
|  [STAGE 2] BLOCKER-01: Centralized Authority Resolution & Route-Level Wiring            |
|       │    - Refactor CutoverManager with strict fail-closed validation                 |
|       │    - Wire CutoverManager into appointment_routes, live_session_routes, wallet  |
|       │    - Eliminate unsafe fire-and-forget background persistence in routes          |
|       │    - Retain MongoDB-primary continuity as active production runtime default     |
|       ▼                                                                                 |
|  [STAGE 3] BLOCKER-02: Transactional Outbox & Resilient Worker                          |
|       │    - Create Alembic migration 0005_transactional_outbox.py (outbox_events)      |
|       │    - Define SQLAlchemy model OutboxEvent with UUID, status, payload, retry      |
|       │    - Implement OutboxWorker with FOR UPDATE SKIP LOCKED & exponential backoff   |
|       │    - Wire outbox commits into repository transaction boundaries                 |
|       ▼                                                                                 |
|  [STAGE 4] BLOCKER-03: Appointment Concurrency & Database-Level Unique Constraint       |
|       │    - Create Alembic migration 0006_appointment_slot_unique_constraint.py        |
|       │    - Add partial unique index uq_active_slot_booking on active slots            |
|       │    - Update AppointmentRepository to catch IntegrityError (23505) -> HTTP 409   |
|       ▼                                                                                 |
|  [STAGE 5] BLOCKER-05: Wallet Ledger & Admin Recharge Integrity                         |
|       │    - Refactor wallet_routes.py recharge_wallet to mirror to PostgreSQL ledger   |
|       │    - Ensure integer-paise calculations, idempotency keys, and dual-ledger sync  |
|       ▼                                                                                 |
|  [STAGE 6] BLOCKER-04 & TEST SUITE: Real PostgreSQL Testing & Concurrency Verification   |
|       │    - Create conftest.py with dynamic PostgreSQL / SQLite test session support   |
|       │    - Execute full test suite and concurrency collision tests                    |
|       ▼                                                                                 |
|  [STAGE 7] BLOCKER-06: Five-App Client Verification & Staging Runbook                   |
|       │    - Verify API schema compatibility across all 5 clients                       |
|       │    - Classify automated vs physical device checks (mark physical as BLOCKED)    |
|       ▼                                                                                 |
|  [STAGE 8] AUDIT ARTIFACTS & FINAL RELEASE GATE                                         |
|            - Generate all 12 formal audit reports under NIVARA_PRODUCTION_AUDIT/        |
|            - Issue final release gate decision                                          |
+-----------------------------------------------------------------------------------------+
```

---

## 2. DETAILED MODULE SPECIFICATIONS

### Module 1: Centralized Authority & Route Wiring (Blocker-01)
* **Files**:
  - `app/db/cutover/cutover_manager.py`
  - `app/services/appointment_routes.py`
  - `app/services/live_session_routes.py`
  - `app/services/wallet_routes.py`
* **Changes**:
  - Add explicit environment check: `CUTOVER_AUTHORITY_MODE` defaulting to `MONGODB_PRIMARY`.
  - Add fail-closed validation: Reject invalid or conflicting authority configurations.
  - In route handlers: Call `cutover_manager.get_authority()`. When `POSTGRES_AUTHORITATIVE` is configured (in test harness), execute transactionally against PostgreSQL and enqueue outbox event. When `MONGODB_PRIMARY` (production default), execute primary mutation in MongoDB.
  - Remove silent `asyncio.create_task()` in critical financial/appointment routes; ensure failures are properly surfaced or queued.

### Module 2: Transactional Outbox & Worker (Blocker-02)
* **Files**:
  - `alembic/versions/0005_transactional_outbox.py`
  - `app/db/postgres/models/outbox.py`
  - `app/db/postgres/models/__init__.py`
  - `app/db/postgres/repositories/outbox_repository.py`
  - `app/db/dual_write/outbox_worker.py`
* **Schema**:
  - `outbox_events`: `id` (UUID), `aggregate_type`, `aggregate_id`, `event_type`, `payload` (JSONB/Text), `status` (PENDING, PROCESSING, PROCESSED, FAILED, DEAD_LETTER), `retry_count`, `next_retry_at`, `last_error`, `idempotency_key`, `created_at`, `processed_at`.
  - Indexes on `(status, next_retry_at)` and `(aggregate_type, aggregate_id)`.
* **Worker**:
  - Selects pending events with `SELECT ... FOR UPDATE SKIP LOCKED` (or equivalent fallback for SQLite tests).
  - Processes events with bounded exponential backoff (e.g., 1s, 2s, 4s, 8s, 16s; max 5 retries).
  - Transitions exhausted events to `DEAD_LETTER`.

### Module 3: Partial Unique Index for Appointments (Blocker-03)
* **Files**:
  - `alembic/versions/0006_appointment_slot_unique_constraint.py`
  - `app/db/postgres/models/appointments.py`
  - `app/db/postgres/repositories/appointment_repository.py`
  - `app/services/appointment_routes.py`
* **Index Definition**:
  - Partial unique index: `uq_active_slot_booking` on `(professional_id, appointment_date, start_time)` WHERE `status NOT IN ('CANCELLED', 'NO_SHOW', 'COMPLETED')`.
* **Repository Catch**:
  - Catch SQLAlchemy `IntegrityError` (checking SQLSTATE 23505 / index name) and raise a domain `SlotConflictError` or return clean HTTP 409 (`SLOT_ALREADY_BOOKED`).

### Module 4: Wallet Ledger & Admin Recharge (Blocker-05)
* **Files**:
  - `app/services/wallet_routes.py`
  - `app/services/wallet_service.py`
  - `app/db/postgres/repositories/wallet_repository.py`
* **Refactoring**:
  - Update `recharge_wallet` and `update_wallet_balance` to record a corresponding ledger transaction in PostgreSQL `wallet_transactions` and update `wallets.balance_paise`.
  - Enforce integer paise calculations (`int(round(amount * 100))`).
  - Maintain idempotency using `idempotency_key` or `reference_id`.

### Module 5: Real PostgreSQL & Integration Testing (Blocker-04)
* **Files**:
  - `tests/conftest.py`
  - `tests/test_postgres_pilot_cutover.py`
  - `tests/test_outbox_worker.py`
  - `tests/test_appointment_concurrency.py`
* **Coverage**:
  - Provide test fixtures supporting both SQLite (for local zero-dependency testing) and live PostgreSQL (via `TEST_POSTGRES_URL` / `POSTGRES_TEST_DATABASE_URL`).
  - Test transactional outbox commit/rollback, concurrency collision on appointment slots, and ledger integrity.

---

## 3. VERIFICATION & ACCEPTANCE CRITERIA
1. No production cutover: `POSTGRES_AUTHORITATIVE` is False by default; MongoDB remains operational primary.
2. All 6 DB-7.1 blockers addressed with code, migrations, tests, and documentation.
3. 12 formal audit markdown reports compiled in `NIVARA_PRODUCTION_AUDIT/`.
