# FINAL BACKEND AND HYBRID DATABASE AUDIT

**Target:** `mental_health_backend/` (`92` route/service modules in `app/services/*.py`)  
**Audited Commit:** `f950962`  
**Audit Date:** 2026-12-02  

---

## 1. Hybrid Database Authority & Schema Verification

- **Runtime Authority (`app/db/cutover/cutover_manager.py`):**
  - Default authority is **`MONGODB_PRIMARY`**.
  - Switching to `POSTGRES_PRIMARY` in production is blocked unless explicit `ALLOW_PRODUCTION_POSTGRES_CUTOVER="authorized"` is set; invalid/missing configurations fail closed to `MONGODB_PRIMARY`.
- **Alembic Migrations (`alembic/versions/`):**
  - **6 / 6 migrations** applied cleanly (`EXIT: 0`) against live **Render PostgreSQL 18.7**:
    1. `0001_initial_postgres_foundation.py` (`0001_foundation`)
    2. `0002_professionals_and_clinical_governance.py` (`0002_professionals`)
    3. `0003_financial_subsystem_orders_webhooks.py` (`0003_financial_subsystem`)
    4. `0004_appointments_and_consultations.py` (`0004_appointments_consultations`)
    5. `0005_transactional_outbox.py` (`0005_transactional_outbox`)
    6. `0006_appointment_slot_unique_constraint.py` (`0006_slot_unique_constraint`)

---

## 2. Independent Verification of Reported Metrics

| Claim | Verification Method & Engine | Observed Result |
| :--- | :--- | :--- |
| **125 / 125 backend tests** | `pytest tests/` (async SQLite `aiosqlite` emulation; 4 live PG tests skipped when `POSTGRES_TEST_URL` unset) | **VERIFIED — 125 passed, 4 skipped** (`reconcile_financial_ledger` & outbox fixes re-verified) |
| **6 / 6 Alembic migrations** | `alembic upgrade head` against live Render PostgreSQL 18.7 | **VERIFIED — EXIT: 0** (`0001_foundation` → `0006_slot_unique_constraint`) |
| **4 / 4 live PG concurrency tests** | `pytest tests/test_live_postgresql_verification.py -v` with `POSTGRES_TEST_URL` against Render PostgreSQL 18.7 | **VERIFIED — 4 passed** (`SELECT FOR UPDATE`, `FOR UPDATE SKIP LOCKED`, `SQLSTATE 23505`, `CHECK (balance_paise >= 0)`) |
| **334 / 334 wallet tx backfill** | `python -m app.db.etl.etl_financial_ledger` against MongoDB + Render PostgreSQL 18.7 | **VERIFIED — extracted=334, inserted=334, skipped=0** |
| **116 wallet reconciliation (0p)** | `python -m app.db.dual_write.reconcile_financial_ledger` (`dry_run=True`) | **VERIFIED — `discrepancy_paise: 0`, `lagging_wallets_count: 0`, `reconciled: true`** |

---

## 3. Financial Ledger, Concurrency, Auth & Clinical Workflows

- **Financial Ledger & 85/15 Policy (`app/db/dual_write/sync_manager.py`, `app/db/postgres/repositories/wallet_repository.py`):**
  - Uses exact integer paise (`BigInteger`), `comm_paise = (gross_paise * 15) // 100`, `prof_payout_paise = gross_paise - comm_paise`.
  - `WalletRepository` enforces `FOR UPDATE` row locks, `CHECK (balance_paise >= 0)`, and `(reference_id, direction, user_id)` idempotency.
- **Appointment Concurrency (`app/services/appointment_routes.py`, `app/db/postgres/repositories/appointment_repository.py`):**
  - Uses Redis distributed slot lock (`appointment:{doctorId}:{date}:{startTime}`) plus PostgreSQL partial unique index `uq_active_slot_booking` (`SQLSTATE 23505` mapped to `SlotConflictError`).
- **Authentication & RBAC:**
  - JWE/JWT token validation, `require_roles(...)` guards, and `security_config.py` production secret checks.
- **Alerting (`app/utils/alert_manager.py`):**
  - Verified that all Redis calls (`zadd`, `zremrangebyscore`, `expire`, `zcard`, `exists`) are properly `await`ed with graceful fallback.

> [!IMPORTANT]
> **Caveat:** While the backend & hybrid DB passed all 125 emulated tests, 4 live Render PostgreSQL 18.7 tests, and 0-paise reconciliation on dev/staging data, the backend is **not yet deployed** on Render (`render.yaml` services `nivara-backend`, `nivara-outbox-worker`, `nivara-reconcile-ledger` require cloud deployment & secrets).
