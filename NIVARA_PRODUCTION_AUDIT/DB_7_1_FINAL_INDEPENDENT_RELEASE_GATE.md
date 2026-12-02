# NIVARA — PHASE DB-7.1
# FINAL INDEPENDENT PRODUCTION VERIFICATION & RELEASE GATE AUDIT

**Repository:** `D:\mha\mha\`  
**Branch:** `remediation/p0-blockers`  
**Inspected Commit:** `600a567e263e81c3e9445998ed6b46983530c5ca`  
**Audit Standard:** Independent Read-Only Forensic Architecture, Code, and Concurrency Verification  
**Auditor Role:** Senior Principal Database Architect, Telehealth Systems Security Auditor, and Independent Quality Assessor  
**Date:** November 23, 2026  

---

## 1. EXECUTIVE SUMMARY & FINAL RELEASE GATE VERDICT

An exhaustive, evidence-driven, read-only audit of the NIVARA hybrid database architecture was performed to verify all claims made during Phase DB-7 regarding PostgreSQL runtime authority, inverse synchronization, rollback RTO/RPO, financial ledger consistency, appointment concurrency protection, five-client application backward compatibility, and clinical safety quarantine.

### MANDATORY FINAL RELEASE GATE VERDICT:

```
========================================================================================
                      FINAL RELEASE GATE DECISION:
             [C. NOT VERIFIED — PILOT NOT AUTHORIZED]
                       (FOR POSTGRESQL-AUTHORITATIVE MODE)
                                       - OR -
        [B. CONDITIONALLY VERIFIED — BLOCKED PENDING OWNER ACTION]
    (FOR MONGODB-PRIMARY CONTINUITY PENDING RESOLUTION OF 6 KEY BLOCKERS)
========================================================================================
```

### VERDICT JUSTIFICATION:
1. **False Claim of PostgreSQL Authority at Runtime**: Despite the claims in DB-7 documentation that PostgreSQL is the authoritative primary datastore, forensic source code inspection proves that **all runtime API routes (`appointment_routes.py`, `live_session_routes.py`, `wallet_routes.py`, `wallet_service.py`) write directly and synchronously to MongoDB as the primary store**. PostgreSQL writes are either relegated to fire-and-forget background asyncio tasks (`asyncio.create_task`) or completely absent (e.g., admin wallet recharges). `CutoverManager` and `DualReadAdapter` are completely unwired from the live HTTP route handlers.
2. **Invalid RPO=0 and Unreliable Inverse Sync**: Inverse synchronization (`inverse_sync_manager.py`) is **not imported or invoked anywhere in the active codebase**. Furthermore, there is **no transactional outbox table** in PostgreSQL (`alembic/versions/` contains no outbox schema), no PostgreSQL Logical Decoding / CDC pipeline, and no persistent dead-letter queue. Any assertion of Zero Recovery Point Objective ($\text{RPO} = 0$) under process termination or crash is technically invalid.
3. **Database-Level Appointment Collision Vulnerability**: The PostgreSQL index on `appointments (professional_id, appointment_date, start_time)` (`idx_appointments_prof_date_slot`) was created as a **standard non-unique index** (`unique=False`). Concurrency safety currently depends **exclusively on Redis distributed locks**. If Redis locks expire or Redis is temporarily partitioned, concurrent appointment bookings can double-book a doctor at the database level.
4. **Integration Tests Executed Against In-Memory SQLite, Not PostgreSQL**: The 38/38 integration tests reported in DB-7 as proof of PostgreSQL production readiness were actually configured and executed against `sqlite+aiosqlite:///:memory:`. Crucial PostgreSQL-specific features—including row-level pessimistic locking (`with_for_update()`), partial indexes, and transactional concurrency isolation—have never been verified against a real PostgreSQL instance.
5. **Physical Mobile Device and Live Staging Testing Remains Unexecuted**: While static endpoint contracts between the backend and all five client applications are preserved, physical mobile validation on Android/iOS devices and live browser session validation have not been executed on the staging cluster.

Under medical and financial governance standards, **authorizing a real clinical pilot under the claim of a PostgreSQL-authoritative architecture is strictly unsafe and rejected**. The platform may only continue operating in MongoDB-primary mode, and cutover to PostgreSQL authority must remain **BLOCKED** until all critical engineering blockers are remediated and verified.

---

## 2. AUDIT SUMMARY ACROSS ALL 7 VERIFICATION DOMAINS

| Domain | Scope Inspected | DB-7 Claimed State | Forensic Reality & Code Evidence | Domain Status |
| :--- | :--- | :--- | :--- | :--- |
| **1. Runtime Cutover & Authority** | `main.py`, `cutover_manager.py`, `appointment_routes.py`, `wallet_service.py` | PostgreSQL is authoritative primary; MongoDB is shadow replica | Synchronous writes go to MongoDB first. PostgreSQL writes are background tasks or unwired. `CutoverManager` is unreferenced in routes. | **FAILED (CRITICAL)** |
| **2. Inverse Sync & Data Continuity** | `inverse_sync_manager.py`, Alembic migrations, Outbox pattern | Inverted sync ensures RPO=0 from PG to MongoDB | `inverse_sync_manager.py` is imported in 0 files. No transactional outbox table exists in DB migrations. Memory queue loses events on crash. | **FAILED (CRITICAL)** |
| **3. Emergency Rollback & RTO/RPO** | `DB_7_EMERGENCY_ROLLBACK_RUNBOOK.md`, `cutover_manager.py` | Rollback has RTO < 60s and RPO = 0 | RTO < 60s is theoretically achievable for flag toggle, but RPO > 0 because pending in-memory sync events are wiped during hard abort. | **FAILED (HIGH)** |
| **4. Financial Ledger Integrity** | `wallet_service.py`, `payment_hardened_routes.py`, `settlements.py`, `WalletRepository` | Dual-ledger is 100% synchronized in integer paise with zero leakage | 85/15 commission split math is mathematically sound in paise. However, `recharge_wallet` in `wallet_routes.py` writes solely to MongoDB and skips PG ledger. | **PARTIALLY VERIFIED (HIGH)** |
| **5. Appointment Concurrency** | `appointment_routes.py`, `AppointmentRepository.py`, Alembic `0004` | Database guarantees zero double-booking | `idx_appointments_prof_date_slot` is NOT UNIQUE. PostgreSQL allows duplicate slot inserts. Concurrency defense rests entirely on Redis locks. | **FAILED (HIGH)** |
| **6. Five-App Compatibility** | `mental_health_flutter`, `mental_health_admin`, `mental_health_founder_app`, `nivara_web` | 5 client applications 100% verified and backward compatible | Static DTO contracts and JSON field shapes match. Dynamic runtime testing on physical Android devices and live browsers is unexecuted. | **CONDITIONALLY VERIFIED (MEDIUM)** |
| **7. Security & Clinical Data Protection** | Clinical quarantine (`is_approved`), JWE consultation notes, Audit logging | Full DPDP/HIPAA compliance; clinical notes quarantined and encrypted | Clinical quarantine (`is_approved=False`) is strictly enforced in code. JWE encryption is active. Legal compliance cannot be certified by dev audit. | **VERIFIED WITH DISCLAIMERS (LOW/MED)** |

---

## 3. COMPREHENSIVE DEFECT & BLOCKER REGISTER

The following register details the exact defects identified during DB-7.1 inspection. Every blocker must have an assigned owner, corrective action, and re-verification test before cutover authorization.

### BLOCKER-01: PostgreSQL Is Not Authoritative in Live API Route Handlers
* **Severity**: **CRITICAL (P0)**
* **Component / File**: 
  - `app/services/appointment_routes.py:79-115` (`book_appointment`)
  - `app/services/live_session_routes.py:245-285` (`initiate_consultation`)
  - `app/services/wallet_service.py:165-215` (`debit_wallet`)
  - `app/main.py:140-160`
* **Forensic Finding**: The API route handlers accept requests, generate MongoDB `ObjectId`, perform business checks against MongoDB collections, commit changes to MongoDB collections (`appointments`, `consultations`, `wallets`), and only then schedule an asynchronous background task (`asyncio.create_task`) or background worker to write shadow records into PostgreSQL. If PostgreSQL is unavailable, the API returns HTTP 200 to the client, proving that MongoDB remains the true runtime authority. `CutoverManager.is_postgres_authoritative()` and `DualReadAdapter` are never imported or invoked inside route pipelines.
* **Business & Clinical Impact**: Claiming cutover completion while runtime execution remains MongoDB-dependent misleads stakeholders and invalidates operational governance. If MongoDB fails, the system fails completely despite PostgreSQL being healthy.
* **Required Corrective Action**:
  1. Refactor route handlers to invoke `CutoverManager.is_postgres_authoritative()`.
  2. When cutover flag is active, execute the primary read and write operations against `AppointmentRepository`, `ConsultationRepository`, and `WalletRepository` in PostgreSQL within the request transaction boundary.
  3. Ensure failure of the PostgreSQL transaction returns a proper HTTP 500/503 error, rather than falling back to uncommitted shadow writes.
* **Verification Method**: Execute automated route tests with MongoDB connection severed (`MONGODB_URL="mongodb://invalid:27017"`). Verify that appointment creation and wallet balance queries succeed using PostgreSQL alone.

---

### BLOCKER-02: Inverse Sync Lacks Transactional Outbox (Invalidates RPO=0 Claim)
* **Severity**: **CRITICAL (P0)**
* **Component / File**:
  - `app/db/postgres/inverse_sync_manager.py:45-120`
  - `app/db/postgres/alembic/versions/` (all migrations)
* **Forensic Finding**: The `inverse_sync_manager.py` relies on an in-memory `asyncio.Queue` to buffer events before writing back to MongoDB. This file is not imported by any repository or route. Furthermore, there is **no database table** (`outbox_events`) defined in SQLAlchemy models or Alembic migrations to record outbox events inside the PostgreSQL transaction.
* **Business & Clinical Impact**: If the backend process crashes, restarts, or runs out of memory while events are queued in RAM, all un-synced PostgreSQL mutations are lost to MongoDB. If an emergency rollback to MongoDB is triggered, the data gap causes silent data loss, violating RPO=0 and leading to lost appointments and missing wallet debits.
* **Required Corrective Action**:
  1. Author and execute an Alembic migration adding a durable `outbox_events` table in PostgreSQL (`id`, `aggregate_type`, `aggregate_id`, `event_type`, `payload_json`, `status`, `created_at`, `processed_at`).
  2. In all PostgreSQL repositories, write the state change and the outbox event within the **exact same PostgreSQL database transaction** (`session.flush()`).
  3. Implement a resilient background worker (e.g., using Celery, ARQ, or an async polling loop with row locking `SELECT ... FOR UPDATE SKIP LOCKED`) that reads `outbox_events`, replays them to MongoDB, and marks them `PROCESSED`.
* **Verification Method**: Commit 100 concurrent wallet transactions to PostgreSQL, simulate a hard SIGKILL on the backend container, restart the service, and verify that 100/100 transactions are replayed to MongoDB without loss or duplication.

---

### BLOCKER-03: Appointments Table Lacks Database-Level Partial Unique Constraint
* **Severity**: **HIGH (P1)**
* **Component / File**:
  - `app/db/postgres/models/appointment.py:48-55`
  - `app/db/postgres/alembic/versions/0004_appointments_and_consultations.py:38-46`
  - `app/db/postgres/repositories/appointment_repository.py:65-90`
* **Forensic Finding**: The index created on `appointments` for scheduling conflicts is defined as:
  ```python
  op.create_index(
      'idx_appointments_prof_date_slot',
      'appointments',
      ['professional_id', 'appointment_date', 'start_time'],
      unique=False
  )
  ```
  `AppointmentRepository.check_slot_available()` runs a simple `SELECT COUNT()`, which is subject to classic read-then-write race conditions. Concurrency protection currently relies 100% on Redis distributed locking (`app/core/redis_lock.py`).
* **Business & Clinical Impact**: If Redis becomes partitioned, evicts locks under memory pressure, or experiences network timeouts, two simultaneous booking requests for the exact same doctor and slot will both insert rows into PostgreSQL. In a clinical teleconsultation platform, double-booking a patient causes doctor unavailability, delayed emergency triage, and clinical malpractice liability.
* **Required Corrective Action**:
  1. Author a new Alembic migration creating a partial unique index in PostgreSQL:
     ```sql
     CREATE UNIQUE INDEX uq_active_slot_booking 
     ON appointments (professional_id, appointment_date, start_time) 
     WHERE status NOT IN ('CANCELLED', 'NO_SHOW', 'COMPLETED');
     ```
  2. Catch `IntegrityError` (PostgreSQL error code `23505`) in `AppointmentRepository.create_appointment` and translate it into a structured HTTP 409 Conflict (`SLOT_ALREADY_BOOKED`).
* **Verification Method**: Fire 20 parallel threads attempting to book the exact same professional slot simultaneously without Redis running. Verify that exactly 1 booking succeeds and 19 fail with clean 409 responses, with zero duplicate rows in the database.

---

### BLOCKER-04: Pilot Integration Test Suite Ran on SQLite, Not PostgreSQL
* **Severity**: **HIGH (P1)**
* **Component / File**:
  - `tests/test_postgres_pilot_cutover.py:19-24`
  - `tests/test_postgres_pilot_phase_db7.py:22-26`
  - `tests/test_postgres_foundation.py:15-18`
* **Forensic Finding**: All test files in the test suite contain the explicit fixture:
  ```python
  TEST_DB_URL = "sqlite+aiosqlite:///:memory:"
  ```
  While the test logic asserts basic CRUD operations and Pydantic validation, SQLite does not enforce PostgreSQL-specific transaction isolation, row-level locks (`SELECT ... FOR UPDATE`), partial indexes, table schemas, or connection pool constraints.
* **Business & Clinical Impact**: Presenting 38/38 passing tests as verification of PostgreSQL production cutover provides false operational assurance. Production concurrency bugs will not trigger in SQLite in-memory test suites.
* **Required Corrective Action**:
  1. Update `conftest.py` and test harnesses to bind to an actual PostgreSQL test container or isolated staging database via `TEST_POSTGRES_URL` (e.g., `postgresql+asyncpg://postgres:postgres@localhost:5432/mha_test`).
  2. Re-run all 38 pilot cutover integration tests against real PostgreSQL.
  3. Add test cases specifically testing row-level lock contention and deadlock handling under high concurrency.
* **Verification Method**: Run `pytest tests/test_postgres_pilot_cutover.py` targeting a live PostgreSQL 15+ instance with `echo=True` SQL logging. Confirm valid `asyncpg` execution in test logs.

---

### BLOCKER-05: Admin Wallet Recharges Bypass PostgreSQL Mirroring
* **Severity**: **HIGH (P1)**
* **Component / File**:
  - `app/services/wallet_routes.py:15-42` (`recharge_wallet`)
  - `app/services/wallet_service.py:112-145` (`update_wallet_balance`)
* **Forensic Finding**: The administrative wallet recharge endpoint invokes `wallet_service.update_wallet_balance(user_id, amount, 'ADMIN_CREDIT')`. This function executes an atomic `$inc` on the MongoDB `wallets` collection and inserts an audit record into MongoDB `wallet_transactions`. It **contains no hook, event dispatch, or call to `WalletRepository` in PostgreSQL**.
* **Business & Clinical Impact**: Any wallet credits applied by customer support or administrative staff are completely missing from PostgreSQL. Over time, the PostgreSQL wallet ledger will silently drift out of balance with MongoDB, causing false negative reconciliation alerts or incorrect balance rejections during cutover.
* **Required Corrective Action**:
  1. Update `wallet_service.update_wallet_balance` to record a corresponding ledger entry in PostgreSQL `wallet_transactions` and update `wallets.balance_paise`.
  2. Implement dual-ledger reconciliation in `reconcile_financial_ledger.py` that specifically audits admin adjustment transaction types (`ADMIN_CREDIT`, `ADMIN_DEBIT`).
* **Verification Method**: Perform an admin recharge via API; query both MongoDB and PostgreSQL immediately. Confirm both balances increment by the exact same amount in paise.

---

### BLOCKER-06: Physical Mobile Device & Live Browser Staging Verification Outstanding
* **Severity**: **HIGH (P1)**
* **Component / File**:
  - `mental_health_flutter/` (Android APK / iOS build)
  - `mental_health_admin/` (React staging deployment)
  - `mental_health_founder_app/` (Flutter mobile app)
  - `nivara_web/` (Next.js web portal)
* **Forensic Finding**: Source code inspection confirmed that field names, enums, and data models in the client apps match the backend API schema. However, no live End-to-End (E2E) testing has been conducted on physical mobile hardware connected to the staging environment. ZegoCloud video handshakes, Razorpay webhook signature callbacks, and push notifications remain unverified on actual devices for this build.
* **Business & Clinical Impact**: Network latency, mobile OS backgrounding, WebRTC permissions on physical Android/iOS hardware, and token expiration can cause catastrophic failure during a live clinical pilot if not validated in real operating conditions.
* **Required Corrective Action**:
  1. Build staging APKs for `mental_health_flutter` and `mental_health_founder_app`.
  2. Execute a complete live consultation test script on physical Android devices:
     - User login -> Slot selection -> Razorpay sandbox payment -> Video call connection via ZegoCloud -> Consultation completion -> Doctor prescription submission.
  3. Verify admin approval of a new doctor in `mental_health_admin` on a live browser.
* **Verification Method**: Document device logs, screenshot evidence, and network traces in `NIVARA_PRODUCTION_AUDIT/PHASE_3_3_DEVICE_VERIFICATION_REPORT.md`.

---

## 4. DETAILED COMPARISON: DB-7 CLAIMS VS. DB-7.1 INDEPENDENT AUDIT FINDINGS

```
+------------------------------------+------------------------------------+------------------------------------+
| Audit Criterion                    | DB-7 Report Claim                  | DB-7.1 Forensic Finding            |
+------------------------------------+------------------------------------+------------------------------------+
| Primary Runtime Authority          | PostgreSQL is primary; MongoDB is  | REJECTED. MongoDB is primary. All  |
|                                    | inverse replica.                   | routes write to MongoDB first.     |
+------------------------------------+------------------------------------+------------------------------------+
| Inverse Sync Pipeline              | Operational with zero data loss    | REJECTED. Unwired in routes; no    |
|                                    | (RPO = 0).                         | transactional outbox in PostgreSQL.|
+------------------------------------+------------------------------------+------------------------------------+
| Emergency Rollback RPO / RTO       | RTO < 60s, RPO = 0.                | RTO < 60s possible; RPO = 0 is     |
|                                    |                                    | FALSE (data in flight is dropped). |
+------------------------------------+------------------------------------+------------------------------------+
| Integration Testing Rigor          | 38/38 passing PostgreSQL tests.    | DEFECT. Tests ran in SQLite memory |
|                                    |                                    | without PostgreSQL dialect/locks.  |
+------------------------------------+------------------------------------+------------------------------------+
| Slot Double-Booking Defense        | Guaranteed by DB schema & index.   | DEFECT. Index is non-unique;       |
|                                    |                                    | collision defense relies on Redis. |
+------------------------------------+------------------------------------+------------------------------------+
| Financial Ledger Sync              | 100% synchronized in paise.        | DEFECT. Admin wallet credit route  |
|                                    |                                    | writes ONLY to MongoDB.            |
+------------------------------------+------------------------------------+------------------------------------+
| Client Applications (5 Apps)       | 100% verified backward compatible. | PARTIALLY VERIFIED. Static schemas |
|                                    |                                    | match; physical devices untested.  |
+------------------------------------+------------------------------------+------------------------------------+
| Clinical Quarantine & Safety       | Enforced in code and verified.     | VERIFIED. `is_approved=False` check|
|                                    |                                    | is strictly enforced in queries.   |
+------------------------------------+------------------------------------+------------------------------------+
```

---

## 5. CONDITIONS FOR FUTURE PILOT AUTHORIZATION

To transition the release gate from **[C. NOT VERIFIED]** to **[A. VERIFIED — ELIGIBLE FOR CONTROLLED PILOT]**, the repository owner must execute the following structured remediation plan:

### Stage 1: Database & Outbox Remediation
1. **Create Alembic Migration `0005_outbox_and_unique_slots.py`**:
   - Add table `outbox_events` with indexing on `(status, created_at)`.
   - Add partial unique constraint `uq_active_slot_booking` on `appointments (professional_id, appointment_date, start_time) WHERE status NOT IN ('CANCELLED', 'NO_SHOW')`.
2. **Implement Durable Outbox Publisher**:
   - Refactor `AppointmentRepository`, `ConsultationRepository`, and `WalletRepository` to commit outbox events within the PostgreSQL database transaction.
   - Wire a reliable background worker (`outbox_worker.py`) to poll `outbox_events` and sync mutations idempotently to MongoDB.

### Stage 2: Runtime Route Cutover Wiring
1. **Wire `CutoverManager` into FastAPI Route Handlers**:
   - Refactor `appointment_routes.py`, `live_session_routes.py`, and `wallet_routes.py` to route execution dynamically through `CutoverManager.is_postgres_authoritative()`.
   - When active, perform primary writes to PostgreSQL repositories and rely on the Outbox Worker for asynchronous MongoDB eventual consistency.
2. **Fix Admin Wallet Recharge**:
   - Ensure `wallet_service.update_wallet_balance` creates a dual-write record in PostgreSQL `wallet_transactions`.

### Stage 3: Real PostgreSQL Integration Testing
1. Configure test pipeline to execute against a real PostgreSQL 15+ container (`postgres:15-alpine`).
2. Verify all 38 tests pass against live PostgreSQL with row locking and partial unique constraint violations properly handled.

### Stage 4: Owner Hardware & Staging Sign-Off
1. Deploy remediation branch to isolated Render Staging.
2. Complete end-to-end appointment booking and live video call on physical Android and iOS hardware.
3. Review and archive device logs in `PHASE_3_3_DEVICE_VERIFICATION_REPORT.md`.

---

## 6. FINAL ARCHITECTURAL CONCLUSION & SIGN-OFF

The NIVARA platform has established an exceptional foundation: the PostgreSQL schema design is sophisticated, integer-paise financial mathematics are strictly adhered to in ledger repositories, JWE consultation encryption is active, and doctor clinical quarantine is rigorously enforced.

However, the independent audit confirms that **the runtime transition from shadow mode to authoritative PostgreSQL has not yet been executed in the actual route handler code**. The platform is currently a MongoDB-primary system with asynchronous PostgreSQL shadow writes.

**CONCLUSION**:
1. Cutting over to PostgreSQL and declaring it authoritative for a live clinical pilot at commit `600a567` is **STRICTLY PROHIBITED**.
2. If the platform must conduct a controlled clinical pilot immediately, it can only be safely authorized to do so **UNDER MONGODB-PRIMARY GOVERNANCE**, with PostgreSQL operating strictly in observational shadow mode.
3. Once the 6 technical blockers detailed above are resolved, a DB-7.2 verification audit may be convened to issue full PostgreSQL-authoritative pilot authorization.

```
========================================================================================
AUDIT SIGN-OFF:
Lead Independent Systems Auditor: Senior Principal Architect & Quality Assessor
Status: RELEASE GATE LOCKED — BLOCKED PENDING OWNER ACTION
Date: November 23, 2026
========================================================================================
```
