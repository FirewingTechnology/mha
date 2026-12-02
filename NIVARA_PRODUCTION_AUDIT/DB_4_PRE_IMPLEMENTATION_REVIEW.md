# NIVARA — PHASE DB-4: PRE-IMPLEMENTATION FINANCIAL ARCHITECTURE REVIEW
**Platform:** NIVARA Mental Health & Teleconsultation Ecosystem  
**Repository Root:** `D:\mha\mha\`  
**Backend:** `mental_health_backend/`  
**Target:** Dual-Write & ETL Pipeline: Financial Subsystem (Wallets, Transactions, Orders, Webhooks, Settlements)  
**Assessment Date:** 19 November 2026  
**Auditor Roles:** Senior FinTech Systems Auditor, Principal Database Architect, and DevSecOps Engineer  
**Status:** APPROVED FOR IMPLEMENTATION  

---

## 1. Executive Summary

Phase DB-4 transitions the financial core of NIVARA to the approved hybrid architecture. Because this domain controls patient wallet balances, Razorpay payment webhooks, teleconsultation billing, and provider settlements, enterprise financial integrity standards are enforced.

In accordance with `DB_1_FINANCIAL_LEDGER_DESIGN.md` and `DB_1_MIGRATION_ROADMAP.md`:
1. **Integer Paise Standard**:
   $$\text{Amount (Paise)} = \text{Amount (INR)} \times 100$$
   Zero floating-point data types (`FLOAT`, `REAL`, `DOUBLE PRECISION`) or operations are permitted in financial persistence.
2. **Double-Entry & Append-Only Ledger**:
   All balance modifications are journaled into `wallet_transactions` with `balance_after_paise` snapshots and directional flags (`CREDIT`, `DEBIT`).
3. **Database-Level Balance Guardrail**:
   `CONSTRAINT ck_wallet_balance_non_negative CHECK (balance_paise >= 0)` actively rejects any operation resulting in a negative balance.
4. **Exact 85:15 Commission Settlement**:
   $$G_{paise} = \text{Gross Fee in Paise}$$
   $$C_{paise} = \lfloor \frac{G_{paise} \times 15}{100} \rfloor$$
   $$E_{paise} = G_{paise} - C_{paise}$$
   $$E_{paise} + C_{paise} \equiv G_{paise} \quad (\text{Zero Remainder Leakage})$$
5. **Two-Phase Row-Level Locking**:
   Mutations execute under `SELECT ... FOR UPDATE` locks on the `wallets` table to serialize concurrent debits and prevent race conditions.
6. **Continuous Financial Reconciliation**:
   Automated reconciliation engine ensures $₹0.00$ discrepancy between MongoDB aggregations and PostgreSQL ledger totals.

---

## 2. Invariants & Financial Guardrails

| Invariant | Implementation Mechanism | Validation Standard |
|---|---|---|
| **No Negative Balances** | `CHECK (balance_paise >= 0)` | Verified by database engine abort on negative debit |
| **No Float Precision Drift** | `BigInteger` paise storage | Zero float arithmetic in models or repositories |
| **Webhook Idempotency** | `payment_webhooks.event_id` UNIQUE | Duplicate Razorpay event IDs return HTTP 200 without double-crediting |
| **Concurrency Serialization** | `SELECT FOR UPDATE` on `wallets` | Concurrent reverse-timer ticks queue cleanly without balance corruption |
| **Zero-Leakage Commission** | $E = G - C$ integer arithmetic | Sum of provider payout and commission exactly matches gross paise |
| **Fault Isolation** | Shadow try-except wrapper | Dual-write glitches log warnings without breaking primary MongoDB payment flows |

---

## 3. MongoDB Collection to PostgreSQL Schema Mapping

| MongoDB Source | PostgreSQL Target | Description |
|---|---|---|
| `wallets` | `wallets` | Materialized user balances in integer paise |
| `wallet_transactions` | `wallet_transactions` | Append-only immutable transaction audit ledger |
| `orders` | `payment_orders` | Razorpay orders (`order_id`, `amount_paise`, `status`) |
| `processed_webhooks` | `payment_webhooks` | Webhook event idempotency deduplication |
| `settlements` / `payouts` | `settlements` | Professional payout batches with 85/15 split math |

---

## 4. Implementation Plan

1. **Domain D Relational Models**:
   - `payment_orders.py`: Razorpay order lifecycle tracking.
   - `payment_webhooks.py`: Webhook event deduplication and signature auditing.
   - `settlements.py`: Provider payout batches and commission settlement.
2. **Alembic Schema Migration**:
   - `0003_financial_subsystem_orders_webhooks.py`: Generates tables, check constraints, foreign keys, and indexes.
3. **Repository Layer**:
   - `PaymentRepository`: Implements order management, webhook deduplication, and zero-leakage 85/15 settlement calculation.
4. **Dual-Write Synchronizer Expansion**:
   - Hook payment order creation, webhook verification, and consultation settlement into `DualWriteSyncManager`.
5. **Ledger Parity & Reconciliation Engine**:
   - `app/db/etl/reconcile_financial_ledger.py`: Reconciles net historical credits, debits, and balances.
6. **Test Verification**:
   - Author `tests/test_postgres_financial_subsystem.py` and run full platform regression tests.
7. **Audit Deliverables**:
   - Compile all 6 Phase DB-4 reports in `NIVARA_PRODUCTION_AUDIT/`.
