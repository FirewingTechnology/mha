# NIVARA — PHASE DB-6: DUAL-READ CUTOVER REPORT
## Dual-Read Architecture, Automated Fallback & API Contract Preservation

**Repository:** `D:\mha\mha\`  
**Date:** 2026-11-20  
**Phase:** DB-6  
**Author:** Mobile Lead, Frontend Architect, Backend Systems Engineer

---

### 1. Dual-Read Mechanism (`app/db/cutover/read_adapter.py`)

To transition traffic to PostgreSQL safely without risk of downtime:
1. `READ_FROM_POSTGRES_PRIMARY` feature flag controls read routing.
2. In `DRY_RUN_READ_POSTGRES` mode:
   - Queries check PostgreSQL first using indexed lookups (`custom_id`, `email`, `appointment_id`, `session_id`).
   - If a record is found, it is serialized into a standard DTO matching existing MongoDB document formats.
   - If a record is missing or if PostgreSQL experiences a transient error, the query automatically falls back to MongoDB with zero user impact.
   - Telemetry tracks `reads_postgres_hits` vs `reads_mongo_fallbacks`.

```
                +-------------------------+
                |   Incoming Client GET   |
                +-------------------------+
                             |
                             v
               +---------------------------+
               |  READ_FROM_POSTGRES_PRIMARY?
               +---------------------------+
                 /                       \
        YES (Dry-Run / Primary)        NO (Shadow Mode)
               /                           \
              v                             v
     +-----------------+          +-----------------+
     | Read PostgreSQL |          |  Read MongoDB   |
     +-----------------+          +-----------------+
        /             \
    Found?          Not Found / Error
      /                 \
     v                   v
[Return PG DTO]    [Fallback to MongoDB]
```

---

### 2. Client Compatibility Audit

All existing clients retain identical response shapes:
- **Patient Profile**: `{ _id, userId, custom_id, email, phoneNumber, isActive, isVerified }`
- **Wallet Balance**: Returns INR float e.g. `150.0`
- **Appointments**: `{ _id, appointment_id, date, startTime, endTime, status, consultationMode, consultationFee }`

Execution evidence: Validated in `tests/test_postgres_cutover_reconciliation.py::test_dual_read_routing_and_transparent_fallback` (PASSED).
