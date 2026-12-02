# NIVARA — PHASE DB-7.2.2: POSTGRESQL VERIFICATION REPORT

**Repository:** `D:\mha\mha\`  
**Submodule:** `mental_health_backend`  
**Audit Phase:** DB-7.2.2 (Updated with Live PostgreSQL 18.7 Verification)  

---

## 1. TEST HARNESS TRANSPARENCY & ENGINE DISCLOSURE

An independent audit requires uncompromising transparency regarding the runtime database engines utilized during verification:

| Verification Category | Runtime Database Engine | Execution Result | Engine Parity Notes |
| :--- | :--- | :--- | :--- |
| **Live PostgreSQL Schema Migrations (`alembic upgrade head`)** | **PostgreSQL 18.7 (Debian, Render Dev Instance)** | **6 / 6 MIGRATIONS PASSED** | Applied `0001_foundation` through `0006_slot_unique_constraint`. Caught and fixed a `VARCHAR(32)` truncation bug in `0006` revision ID (`0006_appointment_slot_unique_constraint` → `0006_slot_unique_constraint`). |
| **Live PostgreSQL Concurrency & Constraint Suite** (`tests/test_live_postgresql_verification.py`) | **PostgreSQL 18.7 (Debian, Render Dev Instance)** | **4 / 4 PASSED** | Verified real `SELECT ... FOR UPDATE`, `FOR UPDATE SKIP LOCKED`, partial unique index `uq_active_slot_booking` (`SQLSTATE 23505`), `CHECK (balance_paise >= 0)`, and transaction rollback. |
| **Automated Unit & Integration Test Suite** (125 tests) | **SQLite 3.45+ (async via `aiosqlite`)** | **125 / 125 PASSED** | Executes in-memory schema, SQLAlchemy ORM relationships, atomic session semantics, repository methods, and outbox state machines. |

> [!IMPORTANT]
> **Audit Rule Enforced:** SQLite in-memory tests and live PostgreSQL 18.7 tests are reported separately. Credentials and connection strings are never recorded in audit artifacts.

---

## 2. LIVE POSTGRESQL 18.7 VERIFICATION EVIDENCE

### 2.1 Alembic Relational Migrations (`alembic/versions/`)
Executed `alembic upgrade head` against live Render PostgreSQL 18.7:
- `0001_initial_postgres_foundation.py` (`0001_foundation`) — **APPLIED**
- `0002_professionals_and_clinical_governance.py` (`0002_professionals`) — **APPLIED**
- `0003_financial_subsystem_orders_webhooks.py` (`0003_financial_subsystem`) — **APPLIED**
- `0004_appointments_and_consultations.py` (`0004_appointments_consultations`) — **APPLIED**
- `0005_transactional_outbox.py` (`0005_transactional_outbox`) — **APPLIED**
- `0006_appointment_slot_unique_constraint.py` (`0006_slot_unique_constraint`) — **APPLIED** (revision ID shortened from 39 chars to 27 chars to fit Alembic's `alembic_version.version_num VARCHAR(32)`).

### 2.2 Live Concurrency & Integrity Tests (`tests/test_live_postgresql_verification.py`)
1. `test_pg_select_for_update_concurrent_debits` — **PASSED**: Two concurrent `8,000`-paise debits against a `10,000`-paise wallet serialized via `SELECT ... FOR UPDATE`; one succeeded (`2,000` paise remaining), one raised `InsufficientWalletBalanceException`.
2. `test_pg_for_update_skip_locked_outbox` — **PASSED**: Two concurrent `OutboxRepository.fetch_pending_events(batch_size=1)` workers claimed distinct `OutboxEvent` rows via `FOR UPDATE SKIP LOCKED` with zero duplicate claims.
3. `test_pg_partial_unique_index_23505_and_slot_reuse` — **PASSED**: Duplicate active appointment slot raised `SlotConflictError` (`SQLSTATE 23505` on `uq_active_slot_booking`), and slot reuse succeeded after `CANCELLED`.
4. `test_pg_check_constraint_and_rollback` — **PASSED**: Direct negative balance update raised `IntegrityError` (`ck_wallet_non_negative_balance`), and transaction rollback preserved the `5,000`-paise balance.

---

## 3. REMAINING PREREQUISITES BEFORE PRODUCTION CUTOVER

1. **Production/Staging Worker & Reconciliation Execution:** Run `MongoOutboxWorker` (`python -m app.db.mongo_outbox.mongo_outbox_worker`) and `python -m app.db.dual_write.reconcile_financial_ledger` against real staging MongoDB + PostgreSQL data and confirm ₹0.00 discrepancy.
2. **Authority Mode:** `DATABASE_AUTHORITY` remains `MONGODB_PRIMARY`. Do **not** enable `POSTGRESQL_PRIMARY` or authorize a clinical pilot until staging reconciliation and end-to-end client verification pass.
