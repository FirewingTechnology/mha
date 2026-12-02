# NIVARA — PHASE DB-7.2
# REPOSITORY BASELINE INSPECTION & PRE-REMEDIATION AUDIT

**Repository:** `D:\mha\mha\`  
**Inspected Commit:** `600a567e263e81c3e9445998ed6b46983530c5ca`  
**Current Branch:** `remediation/p0-blockers`  
**Audit Phase:** DB-7.2  
**Date:** November 23, 2026  
**Auditor:** Senior Principal Backend Architect, PostgreSQL Database Architect, and Independent QA Auditor  

---

## 1. REPOSITORY & WORKING TREE STATE

### Git Baseline
* **Current Branch**: `remediation/p0-blockers`
* **Current HEAD Commit**: `600a567` ("Make list_doctors and list_counselors endpoints public so unauthenticated users can browse professionals")
* **Pre-existing Working Tree State**:
  - The working tree has existing uncommitted modifications in `mental_health_admin`, `mental_health_backend`, `mental_health_flutter`, `nivara_web`, and untracked audit documents in `NIVARA_PRODUCTION_AUDIT/`.
  - **Rule Adherence**: Zero user changes were discarded or reset. Working tree changes are strictly preserved.

---

## 2. EXISTING DATABASE ARCHITECTURE & WRITE PATHS

### Operational Primary Store: MongoDB
* **Engine**: MongoDB with Motor async driver (`app/database/mongo.py`).
* **Collections**: `users`, `patients`, `doctors`, `counselors`, `appointments`, `wallets`, `wallet_transactions`, `calls`, `reviews`.
* **Current Write Paths**:
  - `appointment_routes.py`: Writes directly to `appointment_collection.insert_one(appointment_data)`.
  - `wallet_routes.py` & `wallet_service.py`: Updates MongoDB `wallets` balance via atomic `$inc` and logs to MongoDB `wallet_transactions`.
  - `live_session_routes.py`: Creates session records directly in MongoDB `calls` collection.

### Relational Store: PostgreSQL
* **Engine**: SQLAlchemy 2.0 async engine (`postgresql+asyncpg`) via `app/db/postgres/session.py`.
* **Migrations**: Alembic migrations `0001` to `0004`:
  - `0001_initial_postgres_foundation.py`: Users, profiles, roles, wallets, wallet transactions.
  - `0002_professionals_and_clinical_governance.py`: Professionals, verifications.
  - `0003_financial_subsystem_orders_webhooks.py`: Payment orders, webhooks, settlements.
  - `0004_appointments_and_consultations.py`: Appointments, schedules, consultation sessions, ratings.
* **Current PostgreSQL Write Paths**:
  - Shadow synchronization triggered via `dual_write_manager` or `asyncio.create_task()` background calls.
  - In `wallet_routes.py:recharge_wallet`, PostgreSQL write is completely omitted.

---

## 3. STATUS OF DB-7.1 BLOCKERS & CODE-LEVEL EVIDENCE

| Blocker ID | Severity | Audited Component | Initial Forensic Finding | DB-7.2 Baseline Confirmation |
| :--- | :--- | :--- | :--- | :--- |
| **BLOCKER-01** | P0 Critical | `CutoverManager`, `appointment_routes.py`, `live_session_routes.py` | PostgreSQL authority not wired into route handlers. Primary writes target MongoDB. | **CONFIRMED**. `CutoverManager` is unreferenced in `appointment_routes.py` and `wallet_routes.py`. DualReadAdapter is unwired. |
| **BLOCKER-02** | P0 Critical | `inverse_sync_manager.py`, `alembic/versions/` | No transactional outbox table in PostgreSQL. Queue is in-memory. Crash causes silent event drop. | **CONFIRMED**. No `outbox_events` table exists in migrations `0001`-`0004`. `inverse_sync_manager` not invoked in routes. |
| **BLOCKER-03** | P1 High | `0004_appointments_and_consultations.py:72`, `AppointmentRepository` | `idx_appointments_prof_date_slot` is non-unique (`unique=False`). Relies solely on Redis locks. | **CONFIRMED**. Migration 0004 defines non-unique index. Slot double-booking possible at DB level. |
| **BLOCKER-04** | P1 High | `tests/test_postgres_pilot_cutover.py:45` | Integration test suite ran against `sqlite+aiosqlite:///:memory:`. Real PostgreSQL locking untested. | **CONFIRMED**. Tests hardcode `TEST_DB_URL = "sqlite+aiosqlite:///:memory:"`. Local port 5432 is not running. |
| **BLOCKER-05** | P1 High | `wallet_routes.py:15`, `wallet_service.py:108` | Admin wallet recharge updates MongoDB balance only; skips PostgreSQL ledger. | **CONFIRMED**. `recharge_wallet` calls `update_wallet_balance` which lacks PG `WalletRepository` sync. |
| **BLOCKER-06** | P1 High | `mental_health_flutter`, `mental_health_founder_app`, `nivara_web` | Physical device testing and live video/payment staging testing unexecuted. | **CONFIRMED**. Static contracts match, but physical Android/iOS hardware runs are pending owner execution. |

---

## 4. BASELINE TEST EXECUTION SUMMARY

* **Environment**: Windows 11, Python 3.11.9
* **PostgreSQL Engine**: SQLite in-memory emulation (`sqlite+aiosqlite:///:memory:`)
* **Commands Executed**:
  - `python -m pytest tests/test_postgres_pilot_cutover.py`: **6 passed in 1.65s**
  - `python -m pytest tests/test_postgres_*.py` (all 6 files): **49 passed in 21.23s**
  - `python -m pytest tests/test_security_config.py tests/test_alert_manager.py`: **18 passed in 1.31s**
* **Total Baseline Tests**: 67 passed, 0 failed.
* **Caveat**: All 49 database integration tests passed under SQLite emulation only. PostgreSQL concurrency, `FOR UPDATE SKIP LOCKED`, and partial unique constraints are not verified in this baseline.

---

## 5. MIGRATION RISKS & RECOVERY PREPARATION

1. **Alembic Forward Migration**:
   - Migration `0005` must create `outbox_events` with appropriate indexes.
   - Migration `0006` must create partial unique index `uq_active_slot_booking` on `appointments`.
2. **Backward Compatibility**:
   - All migrations must be non-destructive to existing columns.
   - Downgrade blocks must cleanly drop indexes/tables without touching data in `appointments` or `users`.
3. **Execution Safety**:
   - Production cutover remains **STRICTLY DISABLED**.
   - MongoDB remains the operational primary throughout Phase DB-7.2.
