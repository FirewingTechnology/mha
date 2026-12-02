# NIVARA — PHASE DB-1: FINANCIAL LEDGER & SETTLEMENT SPECIFICATION
**Platform:** NIVARA FinTech & Authoritative Accounting Subsystem  
**Repository:** `D:\mha\mha\`  
**Target Architecture:** PostgreSQL ACID Ledger with Row-Level Locking (`SELECT FOR UPDATE`)  
**Assessment Date:** 19 November 2026  
**Auditor Roles:** Senior FinTech Systems Auditor & Database Architect  

---

## 1. Executive Summary

This document establishes the authoritative financial architecture for the NIVARA platform under the hybrid PostgreSQL model.

Under this specification:
1. **Integer Paise Standard:** Every monetary value is strictly stored as a 64-bit integer (`BIGINT` in PostgreSQL, `int` in Python). Floats are forbidden across all financial tables, schemas, and accounting functions.
2. **Double-Entry & Append-Only Ledger:** The `wallet_transactions` table is an immutable, append-only ledger. Balances are derived by summing credits and debits or synchronized atomically via row-level locks on the `wallets` table.
3. **85:15 Settlement Policy Preservation:** The existing business rule (85% professional payout, 15% platform commission) is preserved with integer division and zero remainder leakage.
4. **Zero Negative Balance Guarantee:** Enforced at two independent defense layers: application bounding (`min(balance, gross)`) and database constraint (`CHECK (balance_paise >= 0)`).

---

## 2. Integer Paise Representation & Floating-Point Prevention

### 2.1 The Floating-Point Hazard
In standard IEEE-754 binary floating-point representation:
- `0.1 + 0.2 = 0.30000000000000004`
- ₹15.00 * 0.15 = `2.25`
- Calculating 10,000 session splits with floats introduces penny drift, leading to reconciliation failures and tax compliance liabilities.

### 2.2 The Integer Paise Invariant
- **Smallest Currency Unit:** 1 Paisa = ₹0.01 INR.
- All database columns and API models use paise:
  - ₹100.00 is represented and stored strictly as `10000` paise.
  - ₹15.50 is represented and stored strictly as `1550` paise.
- Currency conversions occur ONLY at the final presentation layer in Flutter/React:
  `displayRupees = (amountPaise / 100).toFixed(2)`.

---

## 3. Strict 85% Professional / 15% Platform Commission Math

### 3.1 The Mathematical Formulation
Let:
- $M_{billable}$ = billable consultation minutes (integer).
- $R_{paise}$ = frozen consultation rate per minute in paise (integer).
- $G_{paise}$ = gross consultation fee in paise.
- $P_{comm}$ = platform commission percentage (integer, default = 15).
- $C_{paise}$ = platform commission in paise.
- $E_{paise}$ = professional net earnings in paise.

$$G_{paise} = M_{billable} \times R_{paise}$$
$$C_{paise} = \lfloor \frac{G_{paise} \times P_{comm}}{100} \rfloor$$
$$E_{paise} = G_{paise} - C_{paise}$$

### 3.2 Proof of Zero Leakage
Because $E_{paise}$ is defined as the exact difference $G_{paise} - C_{paise}$, the sum of professional earnings and platform commission is identically equal to gross revenue:
$$E_{paise} + C_{paise} = (G_{paise} - C_{paise}) + C_{paise} = G_{paise}$$
- **Remainder Invariant:** Regardless of odd numbers or fractional paise, remainder truncation is absorbed cleanly without creating orphan paise.

#### Test Cases:
| Duration | Rate / Min | Gross Paise ($G$) | Platform Comm ($C$, 15%) | Prof Earning ($E$, 85%) | Check: $C + E == G$ |
|:---:|:---:|:---:|:---:|:---:|:---:|
| 5 mins | ₹20.00 (2,000p) | 10,000 paise (₹100.00) | 1,500 paise (₹15.00) | 8,500 paise (₹85.00) | **10,000 == 10,000 (EXACT)** |
| 7 mins | ₹15.00 (1,500p) | 10,500 paise (₹105.00) | 1,575 paise (₹15.75) | 8,925 paise (₹89.25) | **10,500 == 10,500 (EXACT)** |
| 1 min | ₹17.33 (1,733p) | 1,733 paise (₹17.33) | 259 paise (₹2.59) | 1,474 paise (₹14.74) | **1,733 == 1,733 (EXACT)** |

---

## 4. PostgreSQL ACID Wallet Transaction Lifecycle

### 4.1 Two-Phase Row-Level Locking Algorithm
To prevent race conditions, balance double-spends, and negative wallets across concurrent requests:

```python
# Authoritative PostgreSQL Debit Algorithm
async def debit_wallet_atomic(
    session: AsyncSession,
    user_id: UUID,
    amount_paise: int,
    reason: str,
    reference_id: str
) -> WalletTransaction:
    # 1. Acquire exclusive row-level lock on the user's wallet
    stmt = (
        select(Wallet)
        .where(Wallet.user_id == user_id)
        .with_for_update()  # SELECT ... FOR UPDATE blocks concurrent debits
    )
    result = await session.execute(stmt)
    wallet = result.scalar_one_or_none()
    
    if not wallet:
        raise ValueError("Wallet not found for user")
        
    # 2. Check balance invariant
    if wallet.balance_paise < amount_paise:
        raise InsufficientBalanceException(
            f"Insufficient balance: available={wallet.balance_paise}p, required={amount_paise}p"
        )
        
    # 3. Update materialized balance
    wallet.balance_paise -= amount_paise
    wallet.updated_at = datetime.now(timezone.utc)
    
    # 4. Insert immutable append-only ledger transaction
    tx = WalletTransaction(
        transaction_id=f"TX-DEBIT-{uuid4().hex[:12].upper()}",
        wallet_id=wallet.id,
        user_id=user_id,
        amount_paise=amount_paise,
        direction="DEBIT",
        running_balance_paise=wallet.balance_paise,
        transaction_type="CONSULTATION_DEBIT",
        reference_id=reference_id,
        reason=reason
    )
    session.add(tx)
    
    # 5. Flush and commit inside outer caller transaction
    await session.flush()
    return tx
```

### 4.2 Zero-Negative Wallet Invariant
The database enforces balance non-negativity at the storage engine level:
```sql
ALTER TABLE wallets ADD CONSTRAINT ck_wallet_non_negative CHECK (balance_paise >= 0);
```
If an application bug or concurrent thread attempts to reduce `balance_paise` below 0, PostgreSQL aborts the transaction with an `IntegrityError` (`check_violation`), guaranteeing that no user balance can become negative.

---

## 5. Razorpay Webhook Ingestion & Idempotency Pipeline

```
  Razorpay Webhook Request
            │
            ▼
┌───────────────────────┐
│ 1. Raw Bytes HMAC     │── (Invalid) ──► Log Security Event & Return HTTP 401
│    SHA256 Verification│
└───────────┬───────────┘
            │ (Valid)
            ▼
┌───────────────────────┐
│ 2. PostgreSQL Check:  │── (Exists) ───► Return HTTP 200 {"message": "Already processed"}
│    event_id in DB     │                 (ZERO duplicate wallet credit)
└───────────┬───────────┘
            │ (New Event)
            ▼
┌─────────────────────────────────────────────────────────┐
│ 3. BEGIN PostgreSQL ACID Transaction                   │
│    a. Check payment_id in payment_orders                │
│    b. Lock wallet row: SELECT ... FOR UPDATE            │
│    c. Increment balance_paise                           │
│    d. Insert WalletTransaction(type='TOPUP')            │
│    e. Insert PaymentWebhook(event_id, processed_at)     │
│    f. Update PaymentOrder(status='PAID')                │
│ 4. COMMIT Transaction                                   │
└─────────────────────────────────────────────────────────┘
```

- **Proof of Idempotency:** The unique constraint `UNIQUE (event_id)` on `payment_webhooks` ensures that even under concurrent duplicate delivery from Razorpay, only one transaction can commit. All secondary deliveries trigger a unique violation and return HTTP 200 without duplicate credit.

---

## 6. Reversals & Idempotent Refunds

Refunds are modeled as compensatory append-only transactions rather than database row updates:
1. When a refund is approved, a new `WalletTransaction` is inserted with `direction='CREDIT'`, `transaction_type='REFUND'`.
2. The `refunds` table records the `refund_idempotency_key` and Razorpay refund ID.
3. If an administrator or user double-clicks "Refund", the unique index `UNIQUE (refund_idempotency_key)` catches the duplicate and returns the original refund record.
