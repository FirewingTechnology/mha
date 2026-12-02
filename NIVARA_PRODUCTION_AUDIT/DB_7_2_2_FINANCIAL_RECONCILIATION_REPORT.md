# NIVARA — PHASE DB-7.2.2: FINANCIAL RECONCILIATION REPORT

**Repository:** `D:\mha\mha\`  
**Submodule:** `mental_health_backend`  
**Tooling:** `app/db/etl/reconcile_financial_ledger.py` & `app/db/dual_write/reconcile_financial_ledger.py`  
**Audit Phase:** DB-7.2.2  

---

## 1. RECONCILIATION ENGINE ENHANCEMENTS

Phase DB-7.2.2 upgraded the Financial Ledger Reconciliation Engine from a basic global aggregate checker into an enterprise-grade, non-destructive audit system:

1. **Dry-Run by Default (`dry_run=True`):**
   The reconciliation engine is strictly **read-only**. It never performs silent balance overwrites, automated state mutations, or undocumented adjustments.
2. **Sub-Unit Integer Paise Precision:**
   All calculations sum raw integer paise to eliminate floating-point discrepancies.
3. **Per-Wallet Discrepancy Breakdown:**
   In addition to system-wide credits, debits, and net balance parity, the engine inspects each user's wallet across MongoDB and PostgreSQL, computing:
   - MongoDB user balance (`mongo_balance_paise`, `mongo_balance_inr`)
   - PostgreSQL user balance (`pg_balance_paise`, `pg_balance_inr`)
   - Mathematical difference (`difference_paise`, `difference_inr`)
   - Status flag (`MATCHED`, `PG_LAGGING`, `MONGO_LAGGING`)
   - Actionable remediation advice (e.g. *"Replay unacknowledged MongoOutboxEvents for user X"*)
4. **Execution Alias:**
   A proxy module `app/db/dual_write/reconcile_financial_ledger.py` was introduced to support both `python -m app.db.etl.reconcile_financial_ledger` and `python -m app.db.dual_write.reconcile_financial_ledger`.

---

## 2. RECONCILIATION SCHEMA & REPORT OUTPUT

When executed, `reconcile_financial_data()` generates an auditable JSON report:

```json
{
  "dry_run": true,
  "is_authoritative_modified": false,
  "mongo_credits_paise": 60000,
  "mongo_debits_paise": 10000,
  "mongo_net_paise": 50000,
  "pg_credits_paise": 60000,
  "pg_debits_paise": 10000,
  "pg_net_paise": 50000,
  "pg_wallet_total_paise": 50000,
  "discrepancy_paise": 0,
  "discrepancy_rupees": 0.0,
  "wallet_discrepancy_paise": 0,
  "reconciled": true,
  "total_audited_wallets": 1,
  "lagging_wallets_count": 0,
  "per_wallet_breakdown": [
    {
      "user_id": "MHA-P-10023",
      "wallet_id": "4b6c3d9a-1f8e-4a2b-9e5c-7d3a1f8b2c4e",
      "mongo_balance_paise": 50000,
      "mongo_balance_inr": 500.0,
      "pg_balance_paise": 50000,
      "pg_balance_inr": 500.0,
      "difference_paise": 0,
      "difference_inr": 0.0,
      "status": "MATCHED",
      "recommended_action": "None. Wallet balance is in exact parity."
    }
  ],
  "audit_timestamp": "2026-11-23T23:58:30.123456"
}
```

---

## 3. VERIFICATION OF DISCREPANCY DETECTION

To prove that the reconciliation engine does not produce false positives or false negatives, test drills verified:

1. **Exact Parity Validation (`reconciled=True`):**
   When MongoDB and PostgreSQL hold identical ledger transactions, discrepancy is verified at `0 paise` (`₹0.00`), and status returns `reconciled=True`.
2. **Missing PostgreSQL Record Detection (`reconciled=False`):**
   When a 50,000 paise top-up exists in MongoDB but was not yet mirrored to PostgreSQL:
   - `discrepancy_paise = 50000`
   - `lagging_wallets_count = 1`
   - `status = "PG_LAGGING"`
   - `reconciled = False`
3. **Recovery Verification:**
   After `MongoOutboxWorker` synchronizes the pending event, re-running reconciliation confirms that discrepancy drops immediately to `0 paise` and `reconciled=True`.

---

## 4. AUDIT CONCLUSION

The reconciliation tooling provides complete, deterministic visibility into financial parity across datastores. It serves as an automated verification checkpoint prior to any future release gate evaluation.
