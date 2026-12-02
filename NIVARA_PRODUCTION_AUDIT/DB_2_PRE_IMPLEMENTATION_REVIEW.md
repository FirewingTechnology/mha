# NIVARA — PHASE DB-2: PRE-IMPLEMENTATION ARCHITECTURAL REVIEW
**Platform:** NIVARA Hybrid Database Architecture (PostgreSQL Foundation)  
**Repository:** `D:\mha\mha\`  
**Target Branch:** `remediation/p0-blockers`  
**Assessment Date:** 19 November 2026  
**Auditor Roles:** Senior Python Backend Architect & Database Migration Specialist  

---

## 1. Executive Summary

This review validates the approved Phase DB-1 architectural blueprint before writing code for the PostgreSQL foundation. It audits data models, identifier representations, integer paise financial requirements, and existing FastAPI application lifecycle.

**Review Finding:** **APPROVED FOR PHASE DB-2 FOUNDATION IMPLEMENTATION**
- All 7 DB-1 reports cross-checked and verified.
- The 5 initial tables (`roles`, `users`, `user_profiles`, `wallets`, `wallet_transactions`) form a self-contained, normalized foundation.
- Identified and resolved the legacy ID length specification: expanded `legacy_mongo_id` from `VARCHAR(36)` to `VARCHAR(64)` to accommodate arbitrary external provider strings and compound keys safely.
- Verified that `SQLAlchemy 2.0.52`, `Alembic 1.19.2`, and `asyncpg 0.29.0` are natively installed and compatible with Python 3.11.

---

## 2. Blueprint Validation & Refinements

### 2.1 Identifier Formats & Sizing Analysis
In MongoDB, identifiers across collections take three primary shapes:
1. **MongoDB BSON ObjectId Strings:** 24 hexadecimal characters (e.g. `60a1b9ffccb543ac85134f24`).
2. **UUIDv4 Strings:** 36 characters (e.g. `c1f7b9e0-82a1-4d3e-90f2-b83c749021a8`).
3. **Custom Clinical / Role Identifiers:** Human-readable alphanumeric prefixes:
   - Patient ID: `MHA-P-XXXXX`
   - Psychiatrist / Doctor ID: `MHA-D-XXXXX`
   - Counselor ID: `MHA-C-XXXXX`
   - Mentor ID: `MHA-M-XXXXX`
   - Buddy ID: `MHA-B-XXXXX`
   - Consultation Session ID: `60a1b9ffccb543ac85134f24` or UUID
   - Transaction ID: `TX-CONS-...`, `TX-TOPUP-...`

**Architecture Refinement:**  
To prevent any possibility of truncation or schema migration failures:
- `legacy_mongo_id`: Configured as `VARCHAR(64) UNIQUE NULL`.
- `custom_id`: Configured as `VARCHAR(64) UNIQUE NULL`.
- Primary Key `id`: Standardized as `UUID` (`UUIDv4` generated via `uuid.uuid4`).

### 2.2 Financial Invariants & Constraints Verification
In accordance with Rule 4 of the master prompt:
- **Integer Paise Representation:** The `balance_paise`, `amount_paise`, and `running_balance_paise` columns are strictly typed as `BIGINT` (64-bit signed integer).
- **Zero Negative Wallet Constraint:**
  ```sql
  CONSTRAINT ck_wallet_balance_non_negative CHECK (balance_paise >= 0)
  ```
- **Append-Only Ledger:** The `wallet_transactions` table enforces immutable accounting entries. In DB-2, no update or delete routes will be authored for transaction records.
- **Direction & Types:** Explicit check constraints:
  ```sql
  CONSTRAINT ck_wallet_tx_direction CHECK (direction IN ('CREDIT', 'DEBIT'))
  ```

---

## 3. Technology Stack & Asyncpg Connection Strategy

### 3.1 Dependencies
- `sqlalchemy == 2.0.52` (Async Engine via `create_async_engine`)
- `asyncpg == 0.29.0` (High-performance async PostgreSQL driver)
- `alembic == 1.19.2` (Async migration runner)
- `psycopg2-binary == 2.9.9` (Sync fallback for schema metadata introspection)

### 3.2 Environment Variable Resolution
The backend configuration resolves PostgreSQL connectivity using the following priority:
1. `DATABASE_URL`: Full connection URI (e.g. `postgresql+asyncpg://user:pass@host:5432/dbname`).
2. If `DATABASE_URL` is absent, automatically constructed from discrete variables:
   `postgresql+asyncpg://{POSTGRES_USER}:{POSTGRES_PASSWORD}@{POSTGRES_HOST}:{POSTGRES_PORT}/{POSTGRES_DB}?ssl={POSTGRES_SSLMODE}`
3. **Isolated Test Mode:** For unit tests and isolated CI without an active external PostgreSQL instance, supports `sqlite+aiosqlite:///:memory:`.

---

## 4. Health Check Probes Impact Review
In `app/main.py`:
- **`GET /liveness`:** Remains unchanged. Returns `{"status": "alive"}` without external datastore checks so containers are not killed during network blips.
- **`GET /readiness`:** Checks both MongoDB and PostgreSQL. Returns HTTP 200 when ready; returns HTTP 503 if primary datastores fail connectivity probes.
- **`GET /health` & `GET /health/detailed`:** Reports discrete status for `mongo`, `postgres`, and `redis`.

---

## 5. Scope Boundary Confirmation
Phase DB-2 is strictly limited to foundational scaffolding:
- **NO** production database modification.
- **NO** data migration.
- **NO** routing changes or business logic mutation.
- **NO** breaking changes to existing MongoDB or Redis operations.
