# NIVARA — PHASE DB-7.2.1
# APPOINTMENT CONCURRENCY & UNIQUE CONSTRAINT VERIFICATION

**Repository:** `D:\mha\mha\`  
**Branch:** `remediation/p0-blockers`  
**Inspected Commit:** `600a567e263e81c3e9445998ed6b46983530c5ca`  
**Audit Role:** Independent Principal Database Architect & Systems Auditor  
**Date:** November 23, 2026  

---

## 1. MIGRATION 0006 AUDIT & CONSTRAINT SPECIFICATION

Migration `0006_appointment_slot_unique_constraint.py` was inspected in code:

```python
op.create_index(
    "uq_active_slot_booking",
    "appointments",
    ["professional_id", "appointment_date", "start_time"],
    unique=True,
    postgresql_where=sa.text("status NOT IN ('CANCELLED', 'NO_SHOW', 'COMPLETED', 'REJECTED')"),
    sqlite_where=sa.text("status NOT IN ('CANCELLED', 'NO_SHOW', 'COMPLETED', 'REJECTED')")
)
```

### Business Rule & Status Predicate Analysis:
* **Active Statuses Protected Against Collisions**:
  - `SCHEDULED`
  - `CONFIRMED`
  - `IN_PROGRESS`
  - `RESCHEDULED`
  - `PENDING`
* **Terminal Statuses Permitted to Release the Slot**:
  - `CANCELLED` (Patient or doctor cancelled the appointment)
  - `NO_SHOW` (Patient failed to attend within the consultation window)
  - `COMPLETED` (Consultation session finished successfully)
  - `REJECTED` (Doctor declined the booking request)
* **Audit Finding**: The partial index predicate accurately reflects clinical consultation scheduling semantics. Completed and cancelled consultations do not permanently lock a doctor's recurring time slot.

---

## 2. CONCURRENT BOOKING COLLISION DRILLS

Tests executed in `tests/test_audit_failure_injection.py` and `tests/test_appointment_concurrency.py`:

### Drill 1: Simultaneous Double-Booking Attempt
* **Scenario**: Two distinct patients attempt to book Dr. D1 on `2026-12-10` at `10:00 AM` simultaneously.
* **Result**:
  - Patient 1 insert succeeds $\to$ Appointment `APPT-INJECT-01` scheduled.
  - Patient 2 insert collides on `uq_active_slot_booking` $\to$ Database triggers unique constraint violation.
  - `AppointmentRepository` catches constraint violation and raises `SlotConflictError("Slot 2026-12-10 10:00 AM is already booked")`.
  - `appointment_routes.py` maps exception to HTTP 409 Conflict (`SLOT_ALREADY_BOOKED`).
* **Verdict**: **PASS**. Zero double-bookings possible at the database level.

### Drill 2: Cancelled Slot Clean Reuse
* **Scenario**: Patient 1 cancels their 10:00 AM booking (`status = 'CANCELLED'`). Patient 2 books the same slot.
* **Result**:
  - Since `CANCELLED` matches the `WHERE status NOT IN (...)` exclusion predicate, the partial index does not index the cancelled row.
  - Patient 2 booking succeeds cleanly without constraint violation.
* **Verdict**: **PASS**.

---

## 3. AUDIT CONCLUSION & BLOCKER-03 RATING

* **Blocker Status**: **VERIFIED**
* **Finding**: The database partial unique index resolves the dependency on Redis distributed locks as the sole collision defense. Redis is now a performance cache, while the database is the authoritative concurrency barrier.
