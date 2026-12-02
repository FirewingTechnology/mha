# NIVARA — PHASE DB-4: FINANCIAL DUAL-WRITE ARCHITECTURE REPORT
**Platform:** NIVARA FinTech & Payment Subsystem  
**Repository Root:** `D:\mha\mha\`  
**Backend:** `mental_health_backend/`  
**Target:** Non-Blocking Financial Dual-Write & ACID Ledger Architecture  
**Status:** IMPLEMENTED & VERIFIED  

---

## 1. Executive Summary

Phase DB-4 establishes the financial synchronization pipeline and authoritative ACID ledger for the NIVARA platform. It integrates Razorpay payment orders, webhook event deduplication, wallet mutations in integer paise, and teleconsultation settlement splits with zero remainder leakage.

### Core Architectural Invariants:
1. **Integer Paise Standard**:
   Every monetary amount is stored and calculated strictly as a 64-bit integer (`BIGINT` in PostgreSQL, `int` in Python) denoting paise:
   $$\text{Amount (Paise)} = \text{Amount (INR)} \times 100$$
2. **Double-Entry & Immutable Ledger**:
   Every balance mutation inserts a corresponding entry into `wallet_transactions` recording `direction` (`CREDIT`/`DEBIT`), `amount_paise`, and `running_balance_paise`.
3. **Two-Phase Row-Level Locking**:
   Mutations execute under `SELECT ... FOR UPDATE` locks on the `wallets` table, preventing race conditions or double-spends during concurrent debits.
4. **Exact 85:15 Commission Settlement**:
   $$G_{paise} = \text{Gross Fee in Paise}$$
   $$C_{paise} = \lfloor \frac{G_{paise} \times 15}{100} \rfloor$$
   $$E_{paise} = G_{paise} - C_{paise}$$
   $$E_{paise} + C_{paise} \equiv G_{paise} \quad (\text{Zero Remainder Leakage})$$
5. **Database-Level Non-Negative Constraint**:
   `CONSTRAINT ck_wallet_balance_non_negative CHECK (balance_paise >= 0)` guarantees at the database engine level that no account balance can ever drop below zero paise.

---

## 2. Financial Dual-Write Flow

```mermaid
sequenceDiagram
    autonumber
    actor Patient as Patient Client
    participant API as FastAPI Payment Router
    participant Mongo as MongoDB (Authoritative Primary)
    participant Sync as DualWriteSyncManager
    participant PG as PostgreSQL (Shadow Relational)

    Note over Patient,PG: 1. Wallet Top-up Order Creation
    Patient->>API: POST /api/payments/wallet/create-order
    API->>Mongo: insert_one(razorpay_orders)
    rect rgb(240, 248, 255)
        API->>Sync: sync_payment_order()
        Sync->>PG: INSERT INTO payment_orders
    end
    API-->>Patient: {order_id, amount, currency}

    Note over Patient,PG: 2. Razorpay Webhook Ingestion
    Gateway->>API: POST /api/payments/webhook (HMAC Signature)
    API->>API: Validate HMAC SHA256
    API->>Mongo: Deduplicate in processed_webhooks
    API->>Mongo: Update wallet balance
    rect rgb(230, 245, 230)
        API->>Sync: sync_webhook_event()
        Sync->>PG: INSERT INTO payment_webhooks (event_id UNIQUE)
        API->>Sync: sync_wallet_credit()
        Sync->>PG: SELECT ... FOR UPDATE on wallets
        Sync->>PG: balance_paise += amount_paise
        Sync->>PG: INSERT INTO wallet_transactions
    end
    API-->>Gateway: HTTP 200 {"status": "ok"}
```

---

## 3. Subsystem Components

### 3.1 Relational Models (`app/db/postgres/models/`)
- `PaymentOrder`: Gateway order tracking with check constraint `amount_paise > 0`.
- `PaymentWebhook`: Event deduplication with unique constraint on `event_id`.
- `Settlement`: Practitioner payout batches with exact 85/15 commission integer fields.
- `Wallet`: Materialized balance with `CHECK (balance_paise >= 0)`.
- `WalletTransaction`: Append-only ledger recording running balance snapshots.

### 3.2 `PaymentRepository` (`app/db/postgres/repositories/payment_repository.py`)
- `create_order(...)`: Authoritative order persistence.
- `is_webhook_processed(event_id)`: Gateway event deduplication.
- `record_webhook_event(...)`: Gateway audit log.
- `create_settlement(...)`: Calculates exact 85/15 split without float rounding.

### 3.3 Enhanced `DualWriteSyncManager` (`app/db/dual_write/sync_manager.py`)
- `sync_payment_order(...)`: Shadow writes order creation.
- `sync_webhook_event(...)`: Shadow writes webhook deduplication.
- `sync_wallet_credit(...)`: Atomic wallet credit with ledger entry.
- `sync_consultation_settlement(...)`: Atomic teleconsultation settlement (patient debit, provider credit, zero remainder leakage).

---

## 4. Verification Evidence

- `test_01_payment_orders_and_webhooks_creation`: PASSED
- `test_02_webhook_idempotency_prevents_duplicate_processing`: PASSED
- `test_03_85_15_settlement_exact_math_zero_leakage`: PASSED
- `test_04_dual_write_payment_order_and_credit`: PASSED
- `test_05_atomic_consultation_settlement_ledger`: PASSED
- `test_06_non_negative_balance_check_violation`: PASSED

Financial dual-write operates reliably, enforcing accounting integrity with full blast-radius containment.
