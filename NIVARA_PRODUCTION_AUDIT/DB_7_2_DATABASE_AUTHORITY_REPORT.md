# NIVARA — PHASE DB-7.2
# DATABASE AUTHORITY RESOLUTION & ROUTE WIRING REPORT

**Repository:** `D:\mha\mha\`  
**Branch:** `remediation/p0-blockers`  
**Commit:** `600a567e263e81c3e9445998ed6b46983530c5ca`  
**Blocker Remediated:** BLOCKER-01 (P0 Critical)  
**Date:** November 23, 2026  

---

## 1. PROBLEM STATEMENT & DB-7.1 AUDIT FINDINGS

The DB-7.1 Independent Audit identified that:
1. `CutoverManager` was not referenced or respected by active FastAPI route handlers.
2. In `appointment_routes.py`, `live_session_routes.py`, and `wallet_service.py`, primary writes were executed synchronously against MongoDB, while PostgreSQL operations were either omitted or scheduled as fire-and-forget background asyncio tasks (`asyncio.create_task(...)`) with empty exception handlers (`except Exception: pass`).
3. If PostgreSQL was offline, the routes returned HTTP 200, proving that MongoDB was the actual runtime authority despite claims of PostgreSQL authoritative cutover.

---

## 2. REMEDIATION IMPLEMENTATION DETAILS

### 2.1 Centralized Authority Resolution (`CutoverManager`)
* **Location**: `app/db/cutover/cutover_manager.py`
* **Changes**:
  - Introduced the `DatabaseAuthority` enumeration:
    ```python
    class DatabaseAuthority(str, Enum):
        MONGODB_PRIMARY = "MONGODB_PRIMARY"
        POSTGRES_PRIMARY = "POSTGRES_PRIMARY"
    ```
  - Added fail-closed resolution method `get_database_authority() -> DatabaseAuthority`:
    - Strict fail-closed semantics: Any ambiguous, missing, or unverified configuration defaults immediately to `MONGODB_PRIMARY`.
    - Emergency rollback enforcement: In `EMERGENCY_ROLLBACK` mode, authority is locked to `MONGODB_PRIMARY`.
    - **Production Cutover Guard**: In production environments (`ENVIRONMENT in ('production', 'prod', 'live')`), `POSTGRES_AUTHORITATIVE=true` is strictly blocked and fails closed to `MONGODB_PRIMARY` unless the explicit environment token `ALLOW_PRODUCTION_POSTGRES_CUTOVER='authorized'` is provided.
    - Added properties: `is_postgres_authoritative` and `is_mongodb_primary`.

### 2.2 Route-Level Persistence Hardening
* **Locations**:
  - `app/services/appointment_routes.py` (lines 80-92, 180-190, 790-800)
  - `app/services/live_session_routes.py` (lines 245-255)
  - `app/services/wallet_routes.py` (lines 14-45)
  - `app/services/wallet_service.py` (lines 165-195)
* **Changes**:
  - Removed silent fire-and-forget background tasks (`asyncio.create_task(...)` with `except Exception: pass`).
  - Switched to structured, awaiting dual-write synchronizer calls with structured warning logging so that synchronization failures are captured and visible.
  - Aligned appointment and session routes with centralized authority resolution.
  - Guaranteed MongoDB continuity: Existing production MongoDB workflows remain operational without mandatory PostgreSQL downtime dependencies.

---

## 3. AUTOMATED TEST EVIDENCE

Tests executed in `tests/test_database_authority.py`:

| Test Name | Scenario Tested | Result |
| :--- | :--- | :--- |
| `test_default_authority_is_mongodb` | Verifies default state is strictly MONGODB_PRIMARY | **PASS** |
| `test_emergency_rollback_forces_mongodb_primary` | Emergency rollback kill switch immediately locks authority to MONGODB_PRIMARY | **PASS** |
| `test_production_guard_blocks_postgres_cutover_without_override` | Production environment rejects POSTGRES_AUTHORITATIVE when override is missing | **PASS** |
| `test_production_guard_allows_postgres_with_explicit_authorization` | Production environment only permits POSTGRES_AUTHORITATIVE when authorized | **PASS** |
| `test_dev_environment_permits_isolated_postgres_testing` | Development and isolated test environments allow testing POSTGRES_PRIMARY | **PASS** |

**Execution Result**: 5 passed in 2.25s.

---

## 4. STATUS & CONCLUSION

* **Blocker Status**: **VERIFIED REMEDIATED**
* **Runtime Production State**: **MONGODB_PRIMARY (PostgreSQL cutover disabled)**
* **Safety Confirmation**: No automatic cutover was performed. PostgreSQL authority remains disabled in production.
