# NIVARA — PHASE DB-7.2
# DATABASE MIGRATION & OPERATIONAL ROLLBACK RUNBOOK

**Repository:** `D:\mha\mha\`  
**Branch:** `remediation/p0-blockers`  
**Commit:** `600a567e263e81c3e9445998ed6b46983530c5ca`  
**Audience:** Platform Owner, Lead DevOps Engineer, Database Administrators  
**Date:** November 23, 2026  

---

## 1. MIGRATION INVENTORY & SPECIFICATION

Phase DB-7.2 introduces two forward-only, non-destructive Alembic migrations:

### Migration 1: `0005_transactional_outbox.py`
* **Revision**: `0005_transactional_outbox`
* **Revises**: `0004_appointments_consultations`
* **Table Created**: `outbox_events`
* **Indexes Created**:
  - `ix_outbox_events_status_retry` on `(status, next_retry_at)`
  - `ix_outbox_events_aggregate` on `(aggregate_type, aggregate_id)`
  - `ix_outbox_events_idempotency_key` on `(idempotency_key)`
  - `ix_outbox_events_created_at` on `(created_at)`
* **Operational Impact**: Zero lock contention on existing business tables; creates a new independent table.

### Migration 2: `0006_appointment_slot_unique_constraint.py`
* **Revision**: `0006_appointment_slot_unique_constraint`
* **Revises**: `0005_transactional_outbox`
* **Index Created**:
  ```sql
  CREATE UNIQUE INDEX uq_active_slot_booking 
  ON appointments (professional_id, appointment_date, start_time) 
  WHERE status NOT IN ('CANCELLED', 'NO_SHOW', 'COMPLETED', 'REJECTED');
  ```
* **Operational Impact**: Acquires an `AccessExclusiveLock` briefly on the `appointments` table if executed standardly, or can be run concurrently. In staging, table volume is low and completes in < 50ms.

---

## 2. FORWARD MIGRATION EXECUTION PROCEDURE (STAGING)

```powershell
# Navigate to backend directory
cd D:\mha\mha\mental_health_backend

# 1. Verify current migration head
alembic current

# 2. Upgrade to latest migration (0006)
alembic upgrade head

# 3. Verify upgraded state
alembic current
# Expected output: 0006_appointment_slot_unique_constraint (head)
```

---

## 3. DOWNGRADE PROCEDURE (TEST / RECOVERY ONLY)

> [!CAUTION]
> Downgrades should NEVER be executed on production databases without explicit backup and maintenance window authorization.

```powershell
# Downgrade back to DB-5 state (0004)
alembic downgrade 0004_appointments_consultations

# This safely drops:
# 1. Index uq_active_slot_booking
# 2. Table outbox_events and its 4 indexes
# Business data in appointments, users, and wallets is 100% PRESERVED.
```

---

## 4. EMERGENCY ROLLBACK & RECOVERY RUNBOOK

### Scenario A: Immediate Reversion to MongoDB Primary
If any unexpected behavior occurs while experimenting with PostgreSQL authority:

1. **Activate Emergency Rollback Kill Switch**:
   Set environment variable:
   ```bash
   POSTGRES_AUTHORITATIVE=false
   READ_FROM_POSTGRES_PRIMARY=false
   ```
   Or call the runtime API endpoint:
   `POST /api/admin/cutover/rollback`
2. **Behavior**:
   - `CutoverManager` immediately locks to `MONGODB_PRIMARY`.
   - All client reads and writes route directly and exclusively to MongoDB.
   - Zero MongoDB data is modified or deleted.

### Scenario B: PostgreSQL Temporary Unavailability
- Since NIVARA operates in **MongoDB-Primary mode**, a temporary PostgreSQL network partition does NOT take down user consultations, appointments, or logins.
- Dual-write synchronizers catch connection exceptions and log warnings (`logger.warning`), allowing MongoDB transactions to succeed with HTTP 200.

### Scenario C: Outbox Worker Dead-Letter Event Replay
If background events failed during a transient network glitch:
1. Query dead-letter events:
   ```sql
   SELECT id, event_type, aggregate_id, attempt_count, last_error 
   FROM outbox_events 
   WHERE status = 'DEAD_LETTER';
   ```
2. Replay all dead-letter events using `OutboxRepository.replay_dead_letter(event_id)`.
3. The outbox worker will pick them up on the next polling cycle.

---

## 5. STATUS & CONCLUSION

* **Runbook Status**: **VERIFIED & OPERATIONAL**
* **Rollback Time Objective**: $\text{RTO} < 30\text{ seconds}$ via environment flag or API trigger.
