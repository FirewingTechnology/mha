# NIVARA — PHASE DB-7.1: RUNTIME CUTOVER VERIFICATION
## Independent Verification of Runtime Database Authority & Request Routing

**Repository:** `D:\mha\mha\`  
**Branch:** `remediation/p0-blockers`  
**Audit Date:** 2026-11-23  
**Auditor Roles:** Senior CTO, Healthcare Security Architect, Lead Database Systems Auditor

---

### 1. Executive Verdict & Core Finding

> [!CAUTION]
> **CRITICAL ARCHITECTURAL FINDING: POSTGRESQL IS NOT AUTHORITATIVE AT RUNTIME**  
> An exhaustive source-code audit reveals that despite the claims in Phase DB-7, **PostgreSQL is NOT currently operating as the Authoritative Primary Datastore in application route handlers**.  
> The backend application remains **100% MongoDB-primary**, with PostgreSQL running purely as an asynchronous **Shadow Sink (Dual-Write Replica)**.

---

### 2. Forensic Code Evidence by Subsystem

#### 2.1 Appointments Subsystem (`app/services/appointment_routes.py`)
- **Inspection of `create_appointment` (Line 79)**:
  ```python
  result = await appointment_collection.insert_one(appointment_data)
  if not result.acknowledged:
      return error_response(500, "Failed to create appointment", "Database Error", [])

  # Non-blocking shadow dual-write to PostgreSQL
  try:
      from app.db.dual_write.sync_manager import dual_write_manager
      import asyncio
      asyncio.create_task(dual_write_manager.sync_appointment_created(appointment_data, mongo_id=str(result.inserted_id)))
  except Exception:
      pass
  ```
- **Evidence**:
  1. The primary database write targets MongoDB collection `appointment_collection`.
  2. PostgreSQL write is triggered asynchronously in the background via `asyncio.create_task`.
  3. If PostgreSQL fails or is unreachable, the booking succeeds in MongoDB and returns HTTP 200 to the patient.
  4. At no point is `cutover_manager.is_postgres_authoritative` checked or utilized to route the write directly to PostgreSQL.

#### 2.2 Teleconsultation Sessions Subsystem (`app/services/live_session_routes.py`)
- **Inspection of `start_session` (Line 245) & `accept` (Line 1367)**:
  ```python
  await db["live_sessions"].insert_one(session_doc)
  try:
      from app.db.dual_write.sync_manager import dual_write_manager
      asyncio.create_task(dual_write_manager.sync_live_session_started(session_doc, mongo_id=str(session_doc.get("_id", ""))))
  except Exception:
      pass
  ```
- **Evidence**:
  1. Primary state mutation is committed to MongoDB `live_sessions`.
  2. PostgreSQL sync is purely a shadow background mirror.

#### 2.3 Wallet & Financial Subsystem (`app/services/wallet_service.py` & `wallet_routes.py`)
- **Inspection of `get_wallet_balance` (Lines 83–101)**:
  ```python
  async def get_wallet_balance(user_id: str) -> float:
      aliases = await get_user_id_aliases(user_id)
      pipeline = [
          {"$match": {"$or": [{"toUserId": {"$in": aliases}}, {"fromUserId": {"$in": aliases}}]}},
          {"$group": {
              "_id": None,
              "total_credits": {"$sum": {"$cond": [{"$in": ["$toUserId", aliases]}, "$amount", 0]}},
              "total_debits":  {"$sum": {"$cond": [{"$in": ["$fromUserId", aliases]}, "$amount", 0]}},
          }},
      ]
      result = await mongo_db["wallet_transactions"].aggregate(pipeline).to_list(1)
      if not result:
          return 0.0
      return float(result[0].get("total_credits", 0) - result[0].get("total_debits", 0))
  ```
- **Inspection of `update_wallet_balance` (Lines 157–175)**:
  Writes directly to MongoDB `wallet_transactions` and cached MongoDB `wallet_collection`.
- **Evidence**:
  1. Runtime balance reads query MongoDB `wallet_transactions`, NOT PostgreSQL `wallets`.
  2. General wallet mutations (`update_wallet_balance`) do NOT even invoke PostgreSQL dual-write! PostgreSQL `WalletRepository` is only called in `payment_hardened_routes.py` for Razorpay webhook callbacks.
  3. Any wallet credit initiated via admin `/wallet/recharge_wallet` is committed **ONLY to MongoDB** and never recorded in PostgreSQL!

#### 2.4 Cutover Manager Wiring (`app/db/cutover/cutover_manager.py`)
- Search across the entire backend codebase reveals that `cutover_manager` is imported **ONLY** in:
  - `app/main.py` (lines 287–289: reporting cutover status string in `/health`)
  - Unit test scripts (`tests/test_postgres_cutover_reconciliation.py`, `tests/test_postgres_pilot_cutover.py`)
- **Evidence**:
  `cutover_manager` does NOT govern application routing. Neither `DualReadAdapter` nor `is_postgres_authoritative` is wired into any FastAPI request pipeline.

---

### 3. Application Startup & Database Dependency

#### Inspection of `/readiness` (`app/main.py` Lines 385–404):
```python
@app.get("/readiness")
async def readiness_check():
    errors = []
    # 1. MongoDB probe
    try:
        await client.server_info()
    except Exception as e:
        errors.append(f"mongo: {str(e)}")
        
    # 2. PostgreSQL probe (if configured in environment)
    if os.getenv("DATABASE_URL") or os.getenv("POSTGRES_HOST"):
        if not await is_postgres_healthy():
            errors.append("postgres: connection check failed")
            
    if errors:
        return JSONResponse(status_code=503, content={"status": "not ready", "errors": errors})
    return {"status": "ready"}
```

- **Behavior**:
  - If `DATABASE_URL` or `POSTGRES_HOST` is set, but PostgreSQL is down, `/readiness` returns **HTTP 503**, blocking Kubernetes/Render ingress from routing traffic to the container.
  - If PostgreSQL is unconfigured, the application runs on MongoDB without failing startup.
  - However, if PostgreSQL drops during runtime while configured, the application continues serving traffic because primary writes target MongoDB and catch PostgreSQL errors silently.

---

### 4. Summary Matrix: Actual vs Claimed State

| Dimension | Previous DB-7 Claim | Actual Code Implementation | Audit Verdict |
|---|---|---|---|
| **Authoritative Datastore** | PostgreSQL Primary | MongoDB Primary (routes write to Mongo first) | **FAILED CLAIM** |
| **PostgreSQL Role** | Authoritative Primary Source of Truth | Asynchronous Shadow Dual-Write Sink | **SHADOW ONLY** |
| **MongoDB Role** | Real-Time Archive & Fallback Replica | Authoritative Operational Datastore | **OPERATIONAL PRIMARY** |
| **Cutover Flag Integration** | Active in runtime routing | Inert (only exposed on `/health` endpoint) | **INERT** |
| **Dual-Read Execution** | Active in production queries | Tested in isolation only, not wired in routes | **NOT WIRED** |
