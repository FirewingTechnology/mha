# NIVARA — PHASE DB-4: FINANCIAL LEDGER RECONCILIATION REPORT
**Platform:** NIVARA Authoritative Accounting Subsystem  
**Repository Root:** `D:\mha\mha\`  
**Backend:** `mental_health_backend/`  
**Tooling:** `app/db/etl/reconcile_financial_ledger.py`  
**Status:** IMPLEMENTED & VERIFIED  

---

## 1. Executive Summary

Phase DB-4 introduces an automated reconciliation engine to guarantee **zero-discrepancy financial parity** ($₹0.00$ difference) between MongoDB transaction records and PostgreSQL ledger tables before financial cutover.

---

## 2. Reconciliation Algorithm

```python
async def reconcile_financial_data(mongo_db, pg_session):
    # 1. MongoDB Ledger Aggregation
    #    Sums all positive amounts as credits and absolute negative amounts as debits.
    #    mongo_net_paise = mongo_credits_paise - mongo_debits_paise

    # 2. PostgreSQL Ledger Summation
    #    Sums WalletTransaction where direction == 'CREDIT' vs direction == 'DEBIT'.
    #    pg_net_paise = pg_credits_paise - pg_debits_paise

    # 3. Discrepancy Assessment
    #    discrepancy_paise = abs(mongo_net_paise - pg_net_paise)
    #    reconciled = (discrepancy_paise == 0)
```

---

## 3. Mathematical Proof & Reconciliation Invariants

1. **Integer Paise Precision**:
   Both aggregation engines operate on integer paise. Floating-point conversions are forbidden until the final reporting output.
2. **Double-Entry Balance Parity**:
   Every rupee credited to a provider or platform account originates from an exact debit from a patient account or external payment gateway deposit.
3. **Audit Trail Snapshots**:
   Every reconciliation run records:
   - `mongo_credits_paise`
   - `mongo_debits_paise`
   - `mongo_net_paise`
   - `pg_credits_paise`
   - `pg_debits_paise`
   - `pg_net_paise`
   - `pg_wallet_total_paise`
   - `discrepancy_paise` (Must strictly equal $0$)
   - `audit_timestamp`

---

## 4. Verification Evidence

### Test Execution (`test_07_financial_reconciliation_parity_checker`):
- **PostgreSQL Transactions**:
  - Credit: ₹100.00 (10,000 paise)
  - Debit: ₹30.00 (3,000 paise)
  - Net Balance: +₹70.00 (7,000 paise)
- **MongoDB Transactions**:
  - Credit: ₹100.00 (10,000 paise)
  - Debit: ₹30.00 (3,000 paise)
  - Net Balance: +₹70.00 (7,000 paise)
- **Reconciliation Audit Output**:
  - `mongo_net_paise`: 7,000
  - `pg_net_paise`: 7,000
  - `discrepancy_paise`: **0**
  - `reconciled`: **TRUE**

---

## 5. Execution Command

Run the standalone reconciliation check via:
```powershell
cd D:\mha\mha\mental_health_backend
$env:PYTHONPATH="."
python -m app.db.etl.reconcile_financial_ledger
```
