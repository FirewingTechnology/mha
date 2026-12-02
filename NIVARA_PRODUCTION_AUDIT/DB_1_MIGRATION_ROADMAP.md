# NIVARA — PHASE DB-1: MIGRATION ROADMAP & CUTOVER STRATEGY
**Platform:** NIVARA Hybrid Database Migration Framework  
**Repository:** `D:\mha\mha\`  
**Target Architecture:** Phased Dual-Read/Dual-Write Transition to PostgreSQL Primary  
**Assessment Date:** 19 November 2026  
**Auditor Roles:** Senior Data Migration Architect & DevSecOps Lead  

---

## 1. Executive Summary

This roadmap defines the step-by-step, zero-downtime migration strategy for transitioning NIVARA from a single-datastore MongoDB architecture to the approved **PostgreSQL + MongoDB + Redis** hybrid architecture.

### Migration Safety Rules:
1. **Never perform a Big-Bang cutover:** Transitions must occur incrementally domain-by-domain.
2. **Never delete existing MongoDB data during migration:** The original MongoDB records remain intact as an offline immutable fallback until the end of the 14-day controlled pilot.
3. **Continuous Financial Reconciliation:** No financial cutover occurs until historical ledger totals in PostgreSQL match MongoDB aggregations with ₹0.00 discrepancy.

---

## 2. Phased Migration Execution Timeline

```
┌────────────────────────────────────────────────────────────────────────┐
│                      MIGRATION PHASE TIMELINE                          │
├────────────────────────────────────────────────────────────────────────┤
│                                                                        │
│  [PHASE DB-1]  Read-Only Audit & Schema Blueprint (CURRENT TURN)       │
│                • Inventory, schema DDL, ledger math, API contracts     │
│                • Status: AUDIT COMPLETE — AWAITING OWNER APPROVAL      │
│                                                                        │
│  [PHASE DB-2]  PostgreSQL Foundation & Connection Layer                │
│                • SQLAlchemy 2.0 Async engine, Alembic migrations       │
│                • Health check probe integration, isolated test harness │
│                                                                        │
│  [PHASE DB-3]  Dual-Write & ETL Pipeline: Identity & Professionals    │
│                • Users, profiles, roles, professionals migrated        │
│                • Read from PG with fallback to MongoDB                 │
│                                                                        │
│  [PHASE DB-4]  Dual-Write & ETL Pipeline: Financial Subsystem (CRITICAL)│
│                • Wallets, transactions, orders, webhooks migrated      │
│                • Two-phase row locking activated; integer paise verified│
│                                                                        │
│  [PHASE DB-5]  Dual-Write & ETL Pipeline: Appointments & Consultations │
│                • Live sessions, appointments, ratings, schedules       │
│                • Chat messages remain anchored in MongoDB              │
│                                                                        │
│  [PHASE DB-6]  Staging Verification & Dry-Run Cutover                  │
│                • Full end-to-end regression tests across all 5 apps    │
│                • Reconciliation script verifies exact balance parity   │
│                                                                        │
│  [PHASE DB-7]  Production Controlled Pilot Cutover                    │
│                • Switch default read/write to PostgreSQL               │
│                • Supervised 10–15 patient pilot launch                 │
└────────────────────────────────────────────────────────────────────────┘
```

---

## 3. Data Extraction, Transformation & Loading (ETL) Architecture

### 3.1 ID Mapping Strategy
To seamlessly bridge MongoDB and PostgreSQL without breaking existing references:
1. Every PostgreSQL table includes `legacy_mongo_id VARCHAR(36) UNIQUE`.
2. When extracting from MongoDB:
   - `ObjectId("60a1b9ffccb543ac85134f24")` is converted to string and saved in `legacy_mongo_id`.
   - A new cryptographically random `UUIDv4` is generated as the primary key `id`.
   - An in-memory/database mapping table `mongo_pg_id_map` resolves foreign keys during subsequent ETL steps.

```
MongoDB Document:
  _id: ObjectId("60a1b9ffccb543ac85134f24")
  userId: "MHA-P-10023"
  email: "patient@example.com"
           │
           ▼ (ETL Transformation)
PostgreSQL Record:
  id: 3fa85f64-5717-4562-b3fc-2c963f66afa6 (UUID)
  legacy_mongo_id: "60a1b9ffccb543ac85134f24"
  custom_id: "MHA-P-10023"
  email: "patient@example.com"
```

### 3.2 Financial Reconciliation Script Pattern
Prior to cutting over wallet operations, the migration engine runs an automated parity check:

```python
async def reconcile_financial_data(mongo_db, pg_session):
    print("Reconciling historical financial ledgers...")
    
    # 1. MongoDB Ledger Aggregation
    mongo_pipeline = [
        {"$group": {
            "_id": None,
            "total_credits": {"$sum": {"$cond": [{"$gt": ["$amount", 0]}, "$amount", 0]}},
            "total_debits": {"$sum": {"$cond": [{"$lt": ["$amount", 0]}, {"$abs": "$amount"}, 0]}}
        }}
    ]
    mongo_res = await mongo_db["wallet_transactions"].aggregate(mongo_pipeline).to_list(1)
    mongo_net_rupees = mongo_res[0]["total_credits"] - mongo_res[0]["total_debits"]
    mongo_net_paise = int(round(mongo_net_rupees * 100))
    
    # 2. PostgreSQL Ledger Summation
    pg_res = await pg_session.execute(
        select(
            func.coalesce(func.sum(case((WalletTransaction.direction == 'CREDIT', WalletTransaction.amount_paise), else_=0)), 0),
            func.coalesce(func.sum(case((WalletTransaction.direction == 'DEBIT', WalletTransaction.amount_paise), else_=0)), 0)
        )
    )
    pg_credits, pg_debits = pg_res.one()
    pg_net_paise = pg_credits - pg_debits
    
    # 3. Assert Exact Match
    assert mongo_net_paise == pg_net_paise, (
        f"FINANCIAL RECONCILIATION FAILURE! "
        f"Mongo Net: {mongo_net_paise}p vs PG Net: {pg_net_paise}p (Diff: {abs(mongo_net_paise - pg_net_paise)}p)"
    )
    print(f"✅ FINANCIAL RECONCILIATION PASSED: Net balance {pg_net_paise}p matched with zero discrepancy!")
```

---

## 4. Rollback & Fail-Safe Strategy

If an unexpected error occurs during staging or cutover:
1. **Application Level Toggle:**  
   The application configuration includes a feature flag `USE_POSTGRES_AUTHORITATIVE=true/false`.
2. **Instant Rollback (RTO < 60 seconds):**  
   Setting `USE_POSTGRES_AUTHORITATIVE=false` instantly directs all reads and writes back to MongoDB without requiring redeployment.
3. **Data Loss Prevention:**  
   During the dual-write window, all mutations are mirrored asynchronously to MongoDB, guaranteeing that rolling back does not cause data loss for actions performed during the test window.
