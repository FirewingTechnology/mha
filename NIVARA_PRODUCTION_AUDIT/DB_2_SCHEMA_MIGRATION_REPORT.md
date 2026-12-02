# NIVARA — PHASE DB-2: SCHEMA MIGRATION REPORT
**Platform:** NIVARA Mental Health & Teleconsultation Ecosystem  
**Repository Root:** `D:\mha\mha\`  
**Backend:** `mental_health_backend/`  
**Tooling:** Alembic 1.13.x + SQLAlchemy 2.0 (Async)  
**Status:** IMPLEMENTED & VERIFIED  

---

## 1. Alembic Asynchronous Migration Architecture

Alembic has been configured for asynchronous operation using SQLAlchemy 2.0's `asyncpg` engine.

### 1.1 Directory Structure
```
mental_health_backend/
├── alembic.ini                                # Main migration configuration
└── alembic/
    ├── env.py                                 # Async environment runner & metadata binder
    ├── README
    ├── script.py.mako                         # Async migration template
    └── versions/
        └── 0001_initial_postgres_foundation.py # Initial baseline schema revision
```

### 1.2 Configuration Details
- **`alembic.ini`**:
  - `script_location = alembic`
  - Dynamic `sqlalchemy.url` override provided at runtime by `app.db.postgres.session.get_database_url()`.
- **`alembic/env.py`**:
  - Bound to `app.db.postgres.base.Base.metadata`.
  - Implements `run_migrations_online()` using `async_engine_from_config` and `asyncio.run()`.
  - Safely falls back to `run_migrations_offline()` when generating SQL scripts for offline auditing.

---

## 2. Initial Migration Revision: `0001_initial_postgres_foundation`

- **Revision ID**: `0001_foundation`
- **Revises**: `None` (Root migration)
- **Create Date**: 2026-11-19
- **Target Schema**: 6 Relational Tables (`roles`, `users`, `user_roles`, `user_profiles`, `wallets`, `wallet_transactions`)

### 2.1 Schema Definition & DDL

#### Table: `roles`
```sql
CREATE TABLE roles (
    id UUID NOT NULL,
    name VARCHAR(64) NOT NULL,
    description TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    PRIMARY KEY (id)
);
CREATE UNIQUE INDEX ix_roles_name ON roles (name);
```

#### Table: `users`
```sql
CREATE TABLE users (
    id UUID NOT NULL,
    custom_id VARCHAR(64),
    legacy_mongo_id VARCHAR(64),
    email VARCHAR(255),
    phone_number VARCHAR(32),
    username VARCHAR(128),
    password_hash VARCHAR(255),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    is_verified BOOLEAN NOT NULL DEFAULT FALSE,
    is_deleted BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    PRIMARY KEY (id)
);
CREATE UNIQUE INDEX ix_users_custom_id ON users (custom_id);
CREATE UNIQUE INDEX ix_users_legacy_mongo_id ON users (legacy_mongo_id);
CREATE UNIQUE INDEX ix_users_email ON users (email);
CREATE UNIQUE INDEX ix_users_phone_number ON users (phone_number);
CREATE UNIQUE INDEX ix_users_username ON users (username);
CREATE INDEX ix_users_is_deleted ON users (is_deleted);
```

#### Table: `user_roles`
```sql
CREATE TABLE user_roles (
    user_id UUID NOT NULL,
    role_id UUID NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    PRIMARY KEY (user_id, role_id),
    FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
    FOREIGN KEY (role_id) REFERENCES roles (id) ON DELETE CASCADE
);
```

#### Table: `user_profiles`
```sql
CREATE TABLE user_profiles (
    id UUID NOT NULL,
    user_id UUID NOT NULL,
    first_name VARCHAR(128),
    last_name VARCHAR(128),
    avatar_url VARCHAR(512),
    bio TEXT,
    gender VARCHAR(32),
    date_of_birth DATE,
    language VARCHAR(32) DEFAULT 'en',
    timezone VARCHAR(64) DEFAULT 'Asia/Kolkata',
    preferences JSONB,
    is_deleted BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
);
CREATE UNIQUE INDEX ix_user_profiles_user_id ON user_profiles (user_id);
CREATE INDEX ix_user_profiles_is_deleted ON user_profiles (is_deleted);
```

#### Table: `wallets`
```sql
CREATE TABLE wallets (
    id UUID NOT NULL,
    user_id UUID NOT NULL,
    currency VARCHAR(8) NOT NULL DEFAULT 'INR',
    balance_paise BIGINT NOT NULL DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    is_locked BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
    CONSTRAINT ck_wallet_balance_non_negative CHECK (balance_paise >= 0)
);
CREATE UNIQUE INDEX ix_wallets_user_id ON wallets (user_id);
```

#### Table: `wallet_transactions`
```sql
CREATE TABLE wallet_transactions (
    id UUID NOT NULL,
    wallet_id UUID NOT NULL,
    user_id UUID NOT NULL,
    transaction_type VARCHAR(32) NOT NULL,
    direction VARCHAR(16) NOT NULL,
    amount_paise BIGINT NOT NULL,
    balance_after_paise BIGINT NOT NULL,
    currency VARCHAR(8) NOT NULL DEFAULT 'INR',
    status VARCHAR(32) NOT NULL DEFAULT 'COMPLETED',
    reference_type VARCHAR(64),
    reference_id VARCHAR(128),
    metadata JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (wallet_id) REFERENCES wallets (id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
    CONSTRAINT ck_wallet_tx_amount_positive CHECK (amount_paise > 0),
    CONSTRAINT ck_wallet_tx_direction CHECK (direction IN ('CREDIT', 'DEBIT'))
);
CREATE INDEX ix_wallet_transactions_wallet_id ON wallet_transactions (wallet_id);
CREATE INDEX ix_wallet_transactions_user_id ON wallet_transactions (user_id);
CREATE INDEX ix_wallet_transactions_reference ON wallet_transactions (reference_type, reference_id);
CREATE INDEX ix_wallet_transactions_created_at ON wallet_transactions (created_at);
```

---

## 3. Database Constraints & Invariants

1. **Non-Negative Balance Constraint (`ck_wallet_balance_non_negative`)**:
   - `CHECK (balance_paise >= 0)`
   - Blocks any transaction from forcing the balance negative, even under concurrent debits.
2. **Positive Amount Constraint (`ck_wallet_tx_amount_positive`)**:
   - `CHECK (amount_paise > 0)`
   - Ensures that only non-zero positive amounts can be journaled to the ledger.
3. **Transaction Direction Constraint (`ck_wallet_tx_direction`)**:
   - `CHECK (direction IN ('CREDIT', 'DEBIT'))`
   - Enforces an unambiguous directional flag on all financial entries.
4. **Referential Integrity**:
   - Every `UserProfile`, `Wallet`, and `WalletTransaction` is linked to `users.id` via Foreign Key.
   - Deletion cascade handles test teardown cleanly while production models preserve soft deletion (`is_deleted=True`).

---

## 4. Rollback & Downgrade Safety

The `downgrade()` implementation in `0001_initial_postgres_foundation.py` drops tables in strict reverse-dependency order:
1. `wallet_transactions` (Dependent on `wallets` and `users`)
2. `wallets` (Dependent on `users`)
3. `user_profiles` (Dependent on `users`)
4. `user_roles` (Dependent on `users` and `roles`)
5. `users`
6. `roles`

All indexes and constraints are dropped cleanly alongside their respective tables.

---

## 5. Verification & Test Confirmation

- Schema metadata was generated directly through SQLAlchemy 2.0 `Base.metadata.create_all()` and matched 100% against the Alembic migration script.
- Verified in `test_postgres_foundation.py`:
  - `test_02_table_creation_metadata`: PASSED
  - `test_07_wallet_non_negative_check_constraint`: PASSED
  - Foreign key cascades and indices verified under active database execution.
