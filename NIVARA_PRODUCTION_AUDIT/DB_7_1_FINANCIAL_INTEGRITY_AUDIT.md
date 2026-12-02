# NIVARA — PHASE DB-7.1: FINANCIAL INTEGRITY AUDIT
## Ledger Correctness, Integer Paise Invariants & 85/15 Settlement Audit

**Repository:** `D:\mha\mha\`  
**Branch:** `remediation/p0-blockers`  
**Audit Date:** 2026-11-23  
**Auditor Roles:** Payment Systems Auditor, Financial Software Engineer, Forensic Ledger Specialist

---

### 1. Executive Summary & Verification Verdict

The financial subsystem exhibits a clear architectural dichotomy between the **new PostgreSQL relational layer** (which strictly enforces integer paise, append-only ledgers, row-level locks, and zero-leakage 85/15 commission math) and the **legacy MongoDB runtime services** (which continue using floating-point rupee values and Redis distributed locks).

---

### 2. Forensic Code Audit by Component

#### 2.1 Integer Paise vs Floating Point Currency

| Component | Storage Engine | Data Type | Currency Unit | Integrity Evaluation |
|---|---|---|---|---|
| `wallets` (Postgres) | PostgreSQL | `BigInteger` | Integer Paise | **VERIFIED**: `balance_paise >= 0` check constraint |
| `wallet_transactions` (Postgres) | PostgreSQL | `BigInteger` | Integer Paise | **VERIFIED**: Append-only, strict integer paise |
| `payment_orders` (Postgres) | PostgreSQL | `BigInteger` | Integer Paise | **VERIFIED**: `amount_paise > 0` check constraint |
| `settlements` (Postgres) | PostgreSQL | `BigInteger` | Integer Paise | **VERIFIED**: Exact 85/15 integer split, zero leakage |
| `wallet_service.py` (Runtime) | MongoDB | `float` | INR Rupees | **HIGH RISK**: Uses `float(result[0]['total_credits'] - ...)` |
| `live_session_routes.py` (Runtime) | MongoDB | `float` | INR Rupees | **MODERATE RISK**: Converted to paise in dual-write |

- **Critical Vulnerability in Legacy Service**:
  In `app/services/wallet_service.py` (Line 101):
  ```python
  return float(result[0].get("total_credits", 0) - result[0].get("total_debits", 0))
  ```
  Floating-point subtraction is subject to IEEE 754 precision artifacts (e.g. `0.1 + 0.2 = 0.30000000000000004`). In contrast, the PostgreSQL `WalletRepository` calculates integer paise directly.

#### 2.2 Atomic Operations & Balance Protection

- **PostgreSQL Layer (`WalletRepository`)**:
  - Implements row-level exclusive locking via `with_for_update()`:
    ```python
    stmt = select(Wallet).where(Wallet.user_id == user_id).with_for_update()
    ```
  - Rejects overdrafts atomically: raises `InsufficientWalletBalanceException` if `balance_paise < debit_amount`.
  - Database-level check constraint: `ck_wallet_balance_non_negative (balance_paise >= 0)` guarantees that even an application bug cannot write a negative balance.
- **MongoDB / Redis Layer (`wallet_service.py`)**:
  - Implements distributed Redis lock: `wallet:{user_id}` with 10s timeout.
  - Checks balance in Python (`if current_balance < abs(amount)`) before inserting ledger row.
  - Vulnerability: If Redis connection drops, the lock falls back to `None` and allows concurrent balance mutations to race.

#### 2.3 85/15 Commission Settlement Invariant

In both PostgreSQL (`PaymentRepository`, `ConsultationSessionRepository`) and MongoDB services (`live_session_routes.py`):
```python
comm_paise = (gross_paise * 15) // 100
prof_payout_paise = gross_paise - comm_paise
assert comm_paise + prof_payout_paise == gross_paise, "Commission math leakage!"
```
- **Audit Result**: **VERIFIED WITH ZERO REMAINDER LEAKAGE**.
- Automated test `tests/test_postgres_financial_subsystem.py::test_03_85_15_settlement_exact_math_zero_leakage` validates exact integer math across arbitrary and prime amounts (`1999`, `33333`, `77777`, `100001`, `15` paise).

#### 2.4 Razorpay Webhook Idempotency

- `payment_hardened_routes.py` (Line 727) & `payment_webhooks` table:
  - Validates HMAC-SHA256 signature using `RAZORPAY_WEBHOOK_SECRET`.
  - Deduplicates events using unique index on `event_id`.
  - Duplicate webhook deliveries return HTTP 200 without executing duplicate wallet credits.
- **Audit Result**: **VERIFIED**.

---

### 3. Financial Integrity Findings & Severity

| ID | Finding | Severity | File & Location | Corrective Action |
|---|---|---|---|---|
| **FIN-01** | `update_wallet_balance` does not sync to PostgreSQL | **HIGH** | `app/services/wallet_service.py:108` | Wire `dual_write_manager.sync_wallet_credit/debit` into `wallet_service.py` |
| **FIN-02** | Legacy wallet service uses float rupees | **MEDIUM** | `app/services/wallet_service.py:83` | Migrate `wallet_service.py` to integer paise calculations |
| **FIN-03** | Fallback on Redis lock failure allows race | **MEDIUM** | `app/services/wallet_service.py:140` | Block transaction if Redis is down rather than falling through |
