# NIVARA — PHASE DB-7.1: APPOINTMENT CONCURRENCY AUDIT
## Slot Collision Defense, Concurrency Invariants & Redis Dependency Analysis

**Repository:** `D:\mha\mha\`  
**Branch:** `remediation/p0-blockers`  
**Audit Date:** 2026-11-23  
**Auditor Roles:** Senior Concurrency Engineer, Telehealth Clinical Systems Architect

---

### 1. Executive Summary & Critical Mandate

> [!WARNING]
> **AUDIT MANDATE**: *"Redis must not be the sole source of financial or appointment correctness."*  
> An inspection of the database models, migrations, and repository logic reveals that **Redis is currently the primary barrier preventing concurrent appointment collisions**.  
> The PostgreSQL `appointments` table currently lacks a database-level **Partial Unique Constraint**, leaving a critical concurrency race condition open if Redis restarts or is bypassed.

---

### 2. Forensic Code Evidence: Appointment Booking

#### 2.1 The PostgreSQL Relational Layer (`AppointmentRepository`)
In `app/db/postgres/repositories/appointment_repository.py`:
```python
async def check_slot_available(self, professional_id, appointment_date, start_time) -> bool:
    stmt = select(func.count(Appointment.id)).where(
        and_(
            Appointment.professional_id == professional_id,
            Appointment.appointment_date == appointment_date,
            Appointment.start_time == start_time,
            Appointment.status.not_in(["CANCELLED", "NO_SHOW"])
        )
    )
    result = await self.session.execute(stmt)
    return (result.scalar() or 0) == 0
```
- **The Concurrency Race Condition**:
  - `check_slot_available()` performs a non-locking `SELECT count()`.
  - If two patients submit booking requests for the exact same doctor and slot at the exact same millisecond:
    1. Transaction A executes `check_slot_available()` -> returns `True` (count=0).
    2. Transaction B executes `check_slot_available()` -> returns `True` (count=0).
    3. Transaction A executes `INSERT INTO appointments ...` -> Succeeds.
    4. Transaction B executes `INSERT INTO appointments ...` -> **Succeeds!**
- **Why did Transaction B succeed?**
  In Alembic migration `0004_appointments_and_consultations.py`:
  ```python
  op.create_index("idx_appointments_prof_date_slot", "appointments", ["professional_id", "appointment_date", "start_time"])
  ```
  `idx_appointments_prof_date_slot` is a **NON-UNIQUE index**.
  PostgreSQL engine will happily allow both rows to be inserted.

#### 2.2 The Application Layer (`appointment_routes.py`)
In `app/services/appointment_routes.py` (Lines 41–55):
```python
# REDIS LOCKING: Prevent concurrent booking
redis = await redis_manager.get_client()
lock_key = f"appointment:{appointment.doctorId}:{appointment.date}:{appointment.startTime}"
if redis:
    lock = redis.lock(lock_key, timeout=30, blocking_timeout=1)
    acquired = await lock.acquire()
    if not acquired:
        return error_response(409, "Slot is currently being booked by someone else.", "Conflict", ["Slot locked"])
```
- **Evidence**:
  The application relies strictly on Redis distributed locking to prevent the race condition.
  If Redis crashes, flushes, or suffers a network partition, the application falls through to MongoDB where a compound index exists, but PostgreSQL has **no database-level constraint** to reject the double booking.

---

### 3. Consultation Session Lifecycle & Reverse Timer Concurrency

#### 3.1 Server-Authoritative Billing Timer
- In `app/services/live_session_routes.py`:
  - `startTime` and `connectedAt` are captured server-side in UTC using `datetime.now(timezone.utc)`.
  - Client devices cannot tamper with consultation duration.
  - Heartbeat is tracked in Redis (`heartbeat:{sessionId}`) every 5 seconds.
  - If client disconnects or tab closes, server-side background ping engine (`ping_engine.py`) terminates the session after 30 seconds of inactivity.

#### 3.2 Duplicate Finalization & Settlement Defense
- In `finalize_consultation_session` (`live_session_routes.py` Line 721):
  1. Acquires Redis lock: `lock = redis.lock(f"finalize:{session_id}", timeout=15)`.
  2. Queries session document: if `status in ("completed", "terminated", "cancelled")`, immediately aborts and returns existing receipt.
  3. Uses atomic MongoDB `$set` with condition `{"status": {"$nin": ["completed", "terminated"]}}`.
  - **Verdict**: **VERIFIED**. Duplicate consultation settlement is prevented.

---

### 4. Required Corrective Action

To eliminate single-point-of-failure reliance on Redis for appointment booking:
1. **Create Migration `0005_appointment_slot_unique_index.py`**:
   Execute raw SQL DDL on PostgreSQL:
   ```sql
   CREATE UNIQUE INDEX uq_active_slot_booking 
   ON appointments (professional_id, appointment_date, start_time) 
   WHERE status NOT IN ('CANCELLED', 'NO_SHOW');
   ```
   This guarantees that PostgreSQL will atomically raise `UniqueViolation` (SQLSTATE 23505) if a concurrent race bypasses Redis, providing 100% database-enforced collision defense.
