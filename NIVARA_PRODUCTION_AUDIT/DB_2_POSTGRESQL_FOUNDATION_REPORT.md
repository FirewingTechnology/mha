# NIVARA — PHASE DB-2: POSTGRESQL FOUNDATION IMPLEMENTATION REPORT
**Platform:** NIVARA Mental Health & Teleconsultation Ecosystem  
**Repository Root:** `D:\mha\mha\`  
**Backend:** `mental_health_backend/`  
**Branch:** `remediation/p0-blockers`  
**Status:** IMPLEMENTED & VERIFIED  

---

## 1. Executive Summary

Phase DB-2 establishes the foundational relational data layer for the NIVARA platform. In alignment with the approved DB-1 hybrid architecture (`PostgreSQL + MongoDB + Redis`), Phase DB-2 introduces:
1. **Asynchronous SQLAlchemy 2.0 Engine & Session Architecture**: Fully asynchronous driver stack using `asyncpg` for PostgreSQL in production/staging and `aiosqlite` for isolated test environments.
2. **Core Relational Schema Models**:
   - `roles` & `user_roles` (RBAC authorization)
   - `users` (Identity core supporting legacy MongoDB ObjectId resolution, custom IDs `MHA-*`, UUIDs)
   - `user_profiles` (1:1 personal metadata)
   - `wallets` (Financial accounts with `BIGINT` integer paise and non-negative database check constraints)
   - `wallet_transactions` (Append-only immutable financial audit ledger)
3. **Repository Pattern Implementation**:
   - `UserRepository`: Universal multi-key identifier resolution (Email, Phone, Custom ID, Legacy Mongo ID, UUID) and atomic profile provisioning.
   - `WalletRepository`: Concurrency-safe atomic financial operations using `with_for_update()` row locking, zero floating-point arithmetic, and ledger journaling.
4. **Resilient Health Probes**:
   - Integrated PostgreSQL health checks into `/health`, `/readiness`, and `/health/detailed` while strictly preserving zero-downtime MongoDB and Redis contracts.

---

## 2. Asynchronous SQLAlchemy 2.0 Architecture

### 2.1 Connection Management (`app/db/postgres/session.py`)
- **Dialect Handling**: Dynamically resolves connection URLs. Automatically adapts `postgresql://` and `postgres://` environment strings to `postgresql+asyncpg://`. Accepts `sqlite+aiosqlite:///` for deterministic, zero-dependency testing.
- **Connection Pooling**:
  - `pool_size`: 10 persistent connections
  - `max_overflow`: 20 burst connections
  - `pool_recycle`: 1800 seconds (30 minutes)
  - `pool_pre_ping`: True (verifies connection viability before checkout)
- **Dependency Injection**:
  - `get_db()`: Async generator yielding `AsyncSession` instances scoped per HTTP request with automatic commit/rollback and cleanup.
- **Engine Lifecycle**:
  - `close_postgres_engine()`: Gracefully drains connection pools during FastAPI application shutdown.

### 2.2 Base Declarative Model & Mixins (`app/db/postgres/base.py`)
- **SQLAlchemy 2.0 `DeclarativeBase`**: Modern type-annotated declarative base.
- **`TimestampMixin`**:
  - `created_at`: `DateTime(timezone=True)`, server default `func.now()`
  - `updated_at`: `DateTime(timezone=True)`, server default `func.now()`, onupdate `func.now()`
- **`SoftDeleteMixin`**:
  - `is_deleted`: `Boolean`, default `False`, indexed for performant active-record filtering.
- **`to_dict()` Helper**: Universal serialization handling UUIDs, Decimals, and Datetime objects cleanly.

---

## 3. Relational Data Models (`app/db/postgres/models/`)

### 3.1 Identity & RBAC (`roles.py`, `users.py`, `user_profiles.py`)
```mermaid
erDiagram
    users ||--o{ user_roles : has
    roles ||--o{ user_roles : assigned
    users ||--|| user_profiles : possesses
    users ||--|| wallets : owns
    wallets ||--o{ wallet_transactions : records

    users {
        uuid id PK
        varchar custom_id UK
        varchar legacy_mongo_id UK
        varchar email UK
        varchar phone_number UK
        varchar username UK
        varchar password_hash
        boolean is_active
        boolean is_verified
        boolean is_deleted
        timestamp created_at
        timestamp updated_at
    }

    roles {
        uuid id PK
        varchar name UK
        varchar description
    }

    user_roles {
        uuid user_id PK, FK
        uuid role_id PK, FK
        timestamp created_at
    }

    user_profiles {
        uuid id PK
        uuid user_id FK
        varchar first_name
        varchar last_name
        varchar avatar_url
        text bio
        varchar gender
        date date_of_birth
        varchar language
        varchar timezone
        jsonb preferences
        boolean is_deleted
    }
```

### 3.2 Financial Models (`wallets.py`, `wallet_transactions.py`)
```mermaid
erDiagram
    wallets {
        uuid id PK
        uuid user_id FK
        varchar currency
        bigint balance_paise
        boolean is_active
        boolean is_locked
        timestamp created_at
        timestamp updated_at
    }

    wallet_transactions {
        uuid id PK
        uuid wallet_id FK
        uuid user_id FK
        varchar transaction_type
        varchar direction
        bigint amount_paise
        bigint balance_after_paise
        varchar currency
        varchar status
        varchar reference_type
        varchar reference_id
        jsonb metadata
        timestamp created_at
    }
```

#### Database Constraints:
1. **`ck_wallet_balance_non_negative`**: `CHECK (balance_paise >= 0)`  
   Guarantees at the database engine level that no wallet balance can drop below zero paise under any race condition.
2. **`ck_wallet_tx_amount_positive`**: `CHECK (amount_paise > 0)`  
   Prevents zero or negative transaction entries in the ledger.
3. **`ck_wallet_tx_direction`**: `CHECK (direction IN ('CREDIT', 'DEBIT'))`  
   Enforces strict directional taxonomy.

---

## 4. Repository Implementations (`app/db/postgres/repositories/`)

### 4.1 `UserRepository`
- **Universal Multi-Key Lookups**:
  - `get_by_email(email)`
  - `get_by_phone(phone)`
  - `get_by_username(username)`
  - `get_by_custom_id(custom_id)` (e.g. `MHA-P-10023`, `MHA-D-40012`)
  - `get_by_legacy_mongo_id(mongo_id)` (24-character hexadecimal ObjectId)
  - `resolve_user_flexible(identifier)`: Unified resolver accepting any identifier type without prior knowledge of format.
- **Atomic Creation**:
  - `create_user_with_profile()`: Creates `User` and `UserProfile` atomically within a single transaction unit of work.

### 4.2 `WalletRepository`
- **Concurrency & Atomicity**:
  - `get_or_create_wallet()`: Returns user wallet or creates one initialized to `initial_balance_paise`.
  - `credit_wallet_atomic()`: Executes `SELECT ... FOR UPDATE` row-level lock on the `Wallet` row, updates `balance_paise += amount_paise`, logs immutable `WalletTransaction`, and returns updated balance.
  - `debit_wallet_atomic()`: Executes `SELECT ... FOR UPDATE` lock, checks `balance_paise >= amount_paise` (raising `ValueError("Insufficient balance")` if inadequate), updates `balance_paise -= amount_paise`, logs immutable `WalletTransaction`, and returns updated balance.
  - Zero float operations: All arithmetic uses Python integer paise (`int`).

---

## 5. Health Probe Integration (`app/main.py`)

- **`/health`**: Returns `{"status": "ok", "app": "Mental Health Platform API"}`.
- **`/liveness`**: Returns `{"status": "alive"}` for Kubernetes/Render liveness probes.
- **`/readiness`**: Evaluates MongoDB, Redis, and PostgreSQL (if configured). If PostgreSQL is not configured, marks status as `not_configured` without degrading readiness.
- **`/health/detailed`**: Returns structured latency and connectivity telemetry for `mongodb`, `redis`, and `postgres`.
- **Application Shutdown**: Registered `@app.on_event("shutdown")` invokes `await close_postgres_engine()`.

---

## 6. Verification Status

| Component | Status | Verification Evidence |
|---|---|---|
| PostgreSQL Engine & Session Scaffolding | VERIFIED | `test_01_engine_initialization_and_connectivity` PASSED |
| Table Creation & Metadata | VERIFIED | `test_02_table_creation_metadata` PASSED |
| Role Creation & Uniqueness | VERIFIED | `test_03_role_creation_and_uniqueness` PASSED |
| User & Profile Relationship & Cascade | VERIFIED | `test_04_user_and_profile_relationship_and_foreign_key` PASSED |
| Multi-Key Identifier Resolution | VERIFIED | `test_05_legacy_identifier_resolution` PASSED |
| Wallet Integer Paise & Initializer | VERIFIED | `test_06_wallet_creation_and_integer_paise` PASSED |
| Non-Negative Balance Check Constraint | VERIFIED | `test_07_wallet_non_negative_check_constraint` PASSED |
| Atomic Credit/Debit & Ledger History | VERIFIED | `test_08_atomic_credit_and_debit_ledger` PASSED |
| Insufficient Balance Protection | VERIFIED | `test_09_insufficient_wallet_balance_protection` PASSED |
| Transaction Rollback on Error | VERIFIED | `test_10_transaction_rollback_preserves_balance` PASSED |
| Health & Readiness Probes | VERIFIED | `test_11_health_probes_incorporate_postgres` PASSED |

**Conclusion:** Phase DB-2 foundation implementation is fully complete, self-contained, and verified against all architectural and security requirements.
