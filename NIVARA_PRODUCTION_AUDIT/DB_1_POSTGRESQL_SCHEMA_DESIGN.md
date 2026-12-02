# NIVARA — PHASE DB-1: POSTGRESQL SCHEMA DESIGN SPECIFICATION
**Platform:** NIVARA Mental Health & Teleconsultation Ecosystem  
**Repository:** `D:\mha\mha\`  
**Target Architecture:** PostgreSQL 16+ with SQLAlchemy 2.x Async & Alembic  
**Assessment Date:** 19 November 2026  
**Auditor Roles:** Principal Relational Database Architect & Systems Modeler  

---

## 1. Relational Architecture Principles

1. **Strict Data Integrity:** All structured business relationships are enforced via relational Foreign Keys (`ON DELETE RESTRICT` for financial and clinical records).
2. **Integer Paise Storage:** All monetary values (wallet balances, rates, consultation fees, commissions, refunds) use `BIGINT` representing integer paise (₹1.00 = 100 paise). Floating-point numeric types (`FLOAT`, `DOUBLE`, `REAL`) are strictly banned from financial columns.
3. **Legacy Identifier Compatibility:** Every migrated entity retains a nullable unique `legacy_mongo_id VARCHAR(36)` and `custom_id VARCHAR(64)` (e.g. `MHA-P...`, `MHA-D...`), ensuring 100% backward compatibility with Flutter and React clients.
4. **Auditability & Soft Deletion:** Critical business tables include `created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()`, `updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()`, and `is_deleted BOOLEAN NOT NULL DEFAULT FALSE`.

---

## 2. Domain Schema Definitions

```
┌────────────────────────────────────────────────────────────────────────────────┐
│                       POSTGRESQL ENTITY RELATIONSHIP MAP                       │
├────────────────────────────────────────────────────────────────────────────────┤
│                                                                                │
│   ┌──────────────┐         1:1         ┌────────────────────┐                  │
│   │    users     ├─────────────────────┤   user_profiles    │                  │
│   └───┬──────┬───┘                     └────────────────────┘                  │
│       │      │                                                                 │
│   1:N │      │ 1:1                     1:1         ┌────────────────────────┐  │
│       │      ├─────────────────────────────────────┤      professionals     │  │
│       │      │                                     └───────────┬────────────┘  │
│       │      │ 1:1                     1:1                     │ 1:N           │
│       │      ├─────────────────────────────────────┐           ├────────────┐  │
│       │      │                                     │           │            │  │
│       │  ┌───┴──────────┐                     ┌────┴─────┐ ┌───┴──────────┐ │  │
│       │  │   wallets    │                     │ consent_ │ │ professional_│ │  │
│       │  └───┬──────────┘                     │ records  │ │ verifications│ │  │
│       │      │ 1:N                            └──────────┘ └──────────────┘ │  │
│       │  ┌───┴───────────────┐                                              │  │
│       │  │wallet_transactions│                                              │  │
│       │  └───┬───────────────┘                                              │  │
│       │      │ (Linked)                                                     │  │
│   1:N │      ▼ 1:N                                                     1:N  │  │
│   ┌───┴──────────────┐         1:N         ┌───────────────────────┐ ◄──────┘  │
│   │   appointments   ├─────────────────────┤ consultation_sessions │           │
│   └───┬──────────────┘                     └───┬───────────────┬───┘           │
│       │ 1:1                                    │ 1:1           │ 1:1           │
│   ┌───┴──────────────┐             ┌───────────┴────┐      ┌───┴──────────┐    │
│   │  payment_orders  │             │  professional_ │      │   platform_  │    │
│   └───┬──────────────┘             │    earnings    │      │  commissions │    │
│       │ 1:N                        └────────────────┘      └──────────────┘    │
│   ┌───┴──────────────┐                                                         │
│   │ payment_webhooks │                                                         │
│   └──────────────────┘                                                         │
└────────────────────────────────────────────────────────────────────────────────┘
```

---

## 3. Detailed Table Specifications (DDL Equivalent)

### 3.1 Domain A: Identity, Access & User Profiles

#### Table: `roles`
Defines system authority levels.
```sql
CREATE TABLE roles (
    id SERIAL PRIMARY KEY,
    name VARCHAR(32) UNIQUE NOT NULL,       -- 'patient', 'psychiatrist', 'counselor', 'mentor', 'business_coach', 'buddy', 'admin', 'founder'
    display_name VARCHAR(64) NOT NULL,
    description TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
```

#### Table: `users`
Root authentication and credentials entity.
```sql
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    custom_id VARCHAR(64) UNIQUE,            -- 'MHA-P-10023', 'MHA-D-40012'
    legacy_mongo_id VARCHAR(36) UNIQUE,      -- Old ObjectId string for compatibility
    email VARCHAR(255) UNIQUE,
    phone_number VARCHAR(32) UNIQUE,
    username VARCHAR(64) UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    is_verified BOOLEAN NOT NULL DEFAULT FALSE,
    is_deleted BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_phone ON users(phone_number);
CREATE INDEX idx_users_legacy_id ON users(legacy_mongo_id);
```

#### Table: `user_roles`
User-to-Role assignment.
```sql
CREATE TABLE user_roles (
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    role_id INT NOT NULL REFERENCES roles(id) ON DELETE RESTRICT,
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (user_id, role_id)
);
```

#### Table: `user_profiles`
Personal, clinical, and demographic details.
```sql
CREATE TABLE user_profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID UNIQUE NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    first_name VARCHAR(64),
    last_name VARCHAR(64),
    gender VARCHAR(32),                      -- 'male', 'female', 'non-binary', 'prefer_not_to_say'
    date_of_birth DATE,
    blood_group VARCHAR(16),
    marital_status VARCHAR(32),
    emergency_contact VARCHAR(32),
    avatar_url VARCHAR(512),
    city VARCHAR(64),
    state VARCHAR(64),
    country VARCHAR(64) DEFAULT 'India',
    has_used_free_trial BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_user_profiles_user_id ON user_profiles(user_id);
```

---

### 3.2 Domain B: Professional Management & Clinical Governance

#### Table: `professionals`
Clinical and supportive service providers.
```sql
CREATE TABLE professionals (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID UNIQUE NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    professional_type VARCHAR(32) NOT NULL,  -- 'psychiatrist', 'doctor', 'counselor', 'mentor', 'business_coach', 'buddy'
    qualification VARCHAR(255),
    license_number VARCHAR(128),             -- Mandatory for psychiatrists / doctors / clinical psychologists
    experience_years INT DEFAULT 0,
    short_bio TEXT,
    languages TEXT[],                        -- Array of languages e.g. ['English', 'Hindi']
    specializations TEXT[],
    is_approved BOOLEAN NOT NULL DEFAULT FALSE, -- CLINICAL QUARANTINE: Default False
    approval_status VARCHAR(32) NOT NULL DEFAULT 'PENDING', -- 'PENDING', 'APPROVED', 'REJECTED', 'SUSPENDED'
    approved_by UUID REFERENCES users(id),
    approved_at TIMESTAMPTZ,
    live_status VARCHAR(32) NOT NULL DEFAULT 'offline',     -- 'online', 'offline', 'busy'
    rating NUMERIC(3, 2) NOT NULL DEFAULT 5.00,
    total_reviews INT NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_prof_type_approved ON professionals(professional_type, is_approved);
CREATE INDEX idx_prof_live_status ON professionals(live_status);
```

#### Table: `professional_rates`
Authoritative per-minute and per-session consultation rates in integer paise.
```sql
CREATE TABLE professional_rates (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    professional_id UUID UNIQUE NOT NULL REFERENCES professionals(id) ON DELETE CASCADE,
    chat_rate_per_min_paise BIGINT NOT NULL DEFAULT 1500,     -- ₹15.00 / min
    voice_rate_per_min_paise BIGINT NOT NULL DEFAULT 2500,    -- ₹25.00 / min
    video_rate_per_min_paise BIGINT NOT NULL DEFAULT 3500,    -- ₹35.00 / min
    slot_appointment_fee_paise BIGINT NOT NULL DEFAULT 100000,-- ₹1,000.00 / 45 min
    currency VARCHAR(8) NOT NULL DEFAULT 'INR',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
```

#### Table: `professional_verifications`
Document and license verification audit records.
```sql
CREATE TABLE professional_verifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    professional_id UUID NOT NULL REFERENCES professionals(id) ON DELETE CASCADE,
    document_type VARCHAR(64) NOT NULL,      -- 'RCI_CERTIFICATE', 'MCI_REGISTRATION', 'DEGREE', 'GOVT_ID'
    document_url VARCHAR(512) NOT NULL,
    verification_status VARCHAR(32) NOT NULL DEFAULT 'PENDING',
    reviewer_id UUID REFERENCES users(id),
    reviewer_notes TEXT,
    reviewed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
```

---

### 3.3 Domain C: Appointments & Consultations

#### Table: `appointments`
Scheduled consultations.
```sql
CREATE TABLE appointments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    appointment_id VARCHAR(64) UNIQUE NOT NULL, -- e.g. 'APT-20261119-001'
    patient_id UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    professional_id UUID NOT NULL REFERENCES professionals(id) ON DELETE RESTRICT,
    appointment_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    consultation_mode VARCHAR(32) NOT NULL,  -- 'video', 'audio', 'chat'
    fee_paise BIGINT NOT NULL,               -- Authoritative fee in paise
    payment_status VARCHAR(32) NOT NULL DEFAULT 'PENDING', -- 'PENDING', 'PAID', 'REFUNDED'
    appointment_status VARCHAR(32) NOT NULL DEFAULT 'SCHEDULED', -- 'SCHEDULED', 'COMPLETED', 'CANCELLED', 'RESCHEDULED'
    cancellation_reason TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_prof_slot UNIQUE (professional_id, appointment_date, start_time)
);
CREATE INDEX idx_appointments_patient ON appointments(patient_id);
CREATE INDEX idx_appointments_prof_date ON appointments(professional_id, appointment_date);
```

#### Table: `consultation_sessions`
Live per-minute AstroTalk-style consultations.
```sql
CREATE TABLE consultation_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    session_id VARCHAR(64) UNIQUE NOT NULL,  -- Matches live_sessions.sessionId
    patient_id UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    professional_id UUID NOT NULL REFERENCES professionals(id) ON DELETE RESTRICT,
    mode VARCHAR(32) NOT NULL,               -- 'chat', 'voice', 'video'
    rate_snapshot_paise BIGINT NOT NULL,     -- Rate frozen at connection time
    platform_commission_percent INT NOT NULL DEFAULT 15,
    status VARCHAR(32) NOT NULL,             -- 'INITIATED', 'ACTIVE', 'COMPLETED', 'TERMINATED', 'CANCELLED'
    connected_at TIMESTAMPTZ,
    ended_at TIMESTAMPTZ,
    duration_seconds INT NOT NULL DEFAULT 0,
    billable_minutes INT NOT NULL DEFAULT 0,
    gross_amount_paise BIGINT NOT NULL DEFAULT 0,
    professional_amount_paise BIGINT NOT NULL DEFAULT 0,
    platform_commission_paise BIGINT NOT NULL DEFAULT 0,
    reconciliation_status VARCHAR(32) NOT NULL DEFAULT 'PENDING', -- 'MATCHED', 'MISMATCH_ALERT'
    termination_reason VARCHAR(64),          -- 'USER_ENDED', 'EXPERT_ENDED', 'INSUFFICIENT_BALANCE', 'TIMEOUT'
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_consult_patient ON consultation_sessions(patient_id);
CREATE INDEX idx_consult_prof ON consultation_sessions(professional_id);
CREATE INDEX idx_consult_status ON consultation_sessions(status);
```

---

### 3.4 Domain D: Wallet, Payments & FinTech Subsystem

#### Table: `wallets`
Materialized user wallet balance in integer paise with zero-negative check constraint.
```sql
CREATE TABLE wallets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID UNIQUE NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    balance_paise BIGINT NOT NULL DEFAULT 0,
    currency VARCHAR(8) NOT NULL DEFAULT 'INR',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT ck_wallet_non_negative CHECK (balance_paise >= 0)
);
CREATE INDEX idx_wallets_user ON wallets(user_id);
```

#### Table: `wallet_transactions`
Authoritative append-only financial ledger.
```sql
CREATE TABLE wallet_transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    transaction_id VARCHAR(64) UNIQUE NOT NULL, -- e.g. 'TX-TOPUP-...', 'TX-CONS-...'
    wallet_id UUID NOT NULL REFERENCES wallets(id) ON DELETE RESTRICT,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    counterparty_user_id UUID REFERENCES users(id),
    amount_paise BIGINT NOT NULL,              -- Absolute value in paise
    direction VARCHAR(8) NOT NULL,             -- 'CREDIT', 'DEBIT'
    running_balance_paise BIGINT NOT NULL,     -- Balance after transaction
    transaction_type VARCHAR(32) NOT NULL,     -- 'TOPUP', 'CONSULTATION_DEBIT', 'REFUND', 'ADJUSTMENT'
    reference_id VARCHAR(64),                  -- References payment_orders.order_id or consultation_sessions.session_id
    reason TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_wallet_tx_user ON wallet_transactions(user_id, created_at DESC);
CREATE INDEX idx_wallet_tx_ref ON wallet_transactions(reference_id);
```

#### Table: `payment_orders`
Razorpay order tracking.
```sql
CREATE TABLE payment_orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    razorpay_order_id VARCHAR(64) UNIQUE NOT NULL,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    amount_paise BIGINT NOT NULL,
    currency VARCHAR(8) NOT NULL DEFAULT 'INR',
    order_type VARCHAR(32) NOT NULL,           -- 'WALLET_TOPUP', 'APPOINTMENT_BOOKING'
    status VARCHAR(32) NOT NULL DEFAULT 'CREATED', -- 'CREATED', 'PAID', 'FAILED', 'EXPIRED'
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_razorpay_order_id ON payment_orders(razorpay_order_id);
```

#### Table: `payment_webhooks`
Raw webhook event idempotency and signature deduplication.
```sql
CREATE TABLE payment_webhooks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    event_id VARCHAR(64) UNIQUE NOT NULL,      -- Razorpay event ID (e.g. 'evt_...')
    event_type VARCHAR(64) NOT NULL,           -- 'payment.captured', 'order.paid'
    payment_id VARCHAR(64),                    -- 'pay_...'
    order_id VARCHAR(64),
    payload JSONB NOT NULL,                    -- Raw webhook JSON
    processed_status VARCHAR(32) NOT NULL DEFAULT 'PROCESSED',
    processed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_payment_webhooks_event ON payment_webhooks(event_id);
CREATE INDEX idx_payment_webhooks_pay_id ON payment_webhooks(payment_id);
```

#### Table: `settlements`
Bi-weekly/monthly professional payout batches.
```sql
CREATE TABLE settlements (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    settlement_id VARCHAR(64) UNIQUE NOT NULL,
    professional_id UUID NOT NULL REFERENCES professionals(id) ON DELETE RESTRICT,
    period_start DATE NOT NULL,
    period_end DATE NOT NULL,
    total_gross_paise BIGINT NOT NULL,
    platform_commission_paise BIGINT NOT NULL,
    net_payable_paise BIGINT NOT NULL,
    status VARCHAR(32) NOT NULL DEFAULT 'PENDING', -- 'PENDING', 'PROCESSED', 'RECONCILED', 'ON_HOLD'
    bank_reference VARCHAR(128),
    processed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
```

#### Table: `refunds`
Idempotent customer refunds.
```sql
CREATE TABLE refunds (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    refund_id VARCHAR(64) UNIQUE,              -- Razorpay refund ID ('rfnd_...')
    refund_idempotency_key VARCHAR(64) UNIQUE NOT NULL,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    payment_id VARCHAR(64) NOT NULL,
    amount_paise BIGINT NOT NULL,
    status VARCHAR(32) NOT NULL DEFAULT 'PROCESSED',
    reason TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_refunds_idempotency ON refunds(refund_idempotency_key);
```

---

### 3.5 Domain E: Privacy, Consent & Security Auditing

#### Table: `consent_records`
Digital informed consent and clinical disclaimer acknowledgments.
```sql
CREATE TABLE consent_records (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    consent_type VARCHAR(64) NOT NULL,         -- 'TELECONSULT_TERMS', 'PRIVACY_POLICY', 'CLINICAL_DISCLAIMER'
    version VARCHAR(16) NOT NULL,              -- '2026.1'
    ip_address VARCHAR(45) NOT NULL,
    user_agent TEXT,
    is_granted BOOLEAN NOT NULL DEFAULT TRUE,
    granted_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_consent_user ON consent_records(user_id, consent_type);
```

#### Table: `audit_logs`
Privileged administrative actions and security anomalies.
```sql
CREATE TABLE audit_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    event_type VARCHAR(64) NOT NULL,           -- 'PROFESSIONAL_APPROVED', 'REFUND_INITIATED', 'ROLE_CHANGED'
    actor_id UUID REFERENCES users(id) ON DELETE SET NULL,
    actor_role VARCHAR(32) NOT NULL,
    target_id VARCHAR(64),
    target_type VARCHAR(32),
    ip_address VARCHAR(45),
    details JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_audit_logs_event ON audit_logs(event_type, created_at DESC);
CREATE INDEX idx_audit_logs_actor ON audit_logs(actor_id);
```
