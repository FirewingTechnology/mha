# NIVARA — PHASE DB-7.2.1
# DATABASE AUTHORITY & PRODUCTION SAFEGUARDS AUDIT

**Repository:** `D:\mha\mha\`  
**Branch:** `remediation/p0-blockers`  
**Inspected Commit:** `600a567e263e81c3e9445998ed6b46983530c5ca`  
**Audit Role:** Independent Principal Database Architect & Systems Auditor  
**Date:** November 23, 2026  

---

## 1. CENTRALIZED AUTHORITY CONTROLLER AUDIT

The implementation of `CutoverManager` ([app/db/cutover/cutover_manager.py](file:///D:/mha/mha/mental_health_backend/app/db/cutover/cutover_manager.py)) was forensically audited to verify that authority resolution is centralized, fail-closed, and tamper-resistant:

```python
class DatabaseAuthority(str, Enum):
    MONGODB_PRIMARY = "MONGODB_PRIMARY"
    POSTGRES_PRIMARY = "POSTGRES_PRIMARY"
```

### Fail-Closed Safeguard Rules:
1. **Default Production Authority**: `get_database_authority()` defaults strictly to `MONGODB_PRIMARY`.
2. **Production Cutover Guard**:
   ```python
   if self._postgres_authoritative:
       if is_production:
           prod_override = os.getenv("ALLOW_PRODUCTION_POSTGRES_CUTOVER", "").strip()
           if prod_override != "authorized":
               logger.critical(
                   "[CutoverManager] BLOCKED: POSTGRES_AUTHORITATIVE is enabled in production without "
                   "ALLOW_PRODUCTION_POSTGRES_CUTOVER='authorized'. Failing closed to MONGODB_PRIMARY."
               )
               return DatabaseAuthority.MONGODB_PRIMARY
       return DatabaseAuthority.POSTGRES_PRIMARY
   ```
   An accidental deployment of `POSTGRES_AUTHORITATIVE=true` in production will **fail closed to MONGODB_PRIMARY** unless the explicit token `ALLOW_PRODUCTION_POSTGRES_CUTOVER='authorized'` is supplied.
3. **Emergency Rollback Enforcement**: In `EMERGENCY_ROLLBACK` mode, authority is locked to `MONGODB_PRIMARY`, regardless of any other flag.

---

## 2. ROUTE-LEVEL PERSISTENCE AUDIT

All primary HTTP route handlers responsible for business state mutations were audited:

| Route Handler | File & Lines | Primary Write Target | Secondary / Shadow Target | Authority Switching Risk |
| :--- | :--- | :--- | :--- | :--- |
| `POST /api/appointments` | `appointment_routes.py:79-95` | MongoDB `appointments` | PostgreSQL `sync_appointment_created` | **ZERO (Locked to MongoDB)** |
| `POST /api/appointments-counselor` | `appointment_routes.py:175-190` | MongoDB `appointments` | PostgreSQL `sync_appointment_created` | **ZERO (Locked to MongoDB)** |
| `PUT /api/appointments/{id}/status` | `appointment_routes.py:785-800` | MongoDB `appointments` | PostgreSQL `sync_appointment_status` | **ZERO (Locked to MongoDB)** |
| `POST /api/live-sessions/create` | `live_session_routes.py:245-255` | MongoDB `live_sessions` | PostgreSQL `sync_live_session_started` | **ZERO (Locked to MongoDB)** |
| `POST /api/wallet/recharge_wallet` | `wallet_routes.py:15-42` | MongoDB `wallets` | PostgreSQL `credit_wallet_atomic` | **ZERO (Locked to MongoDB)** |

### Silent Authority Switching Check:
* **Question**: Does any route or health check silently switch database authority if MongoDB or PostgreSQL experiences high latency or drops connections?
* **Finding**: **NO**. Database authority is determined solely by `CutoverManager.get_database_authority()`. Health checks in `main.py` report connection health as telemetry only and do not alter routing flags.

---

## 3. AUDIT CONCLUSION & BLOCKER-01 RATING

* **Blocker Status**: **VERIFIED**
* **Active Runtime Authority**: **MONGODB_PRIMARY**
* **Safety Confirmation**: Production cutover remains strictly blocked. PostgreSQL authority is disabled.
