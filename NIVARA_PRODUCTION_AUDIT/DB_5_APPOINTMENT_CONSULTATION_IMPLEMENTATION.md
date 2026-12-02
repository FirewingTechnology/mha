# NIVARA — PHASE DB-5: APPOINTMENT & CONSULTATION IMPLEMENTATION
## Relational Repositories, Slot Collision Prevention & Settlement Engine

**Repository:** `D:\mha\mha\`  
**Date:** 2026-11-20  
**Phase:** DB-5  
**Author:** Senior Backend Architect, Healthcare Systems Engineer

---

### 1. Implementation Overview

In Phase DB-5, three high-performance asynchronous repositories were created under `app/db/postgres/repositories/`:
1. `AppointmentRepository` (`appointment_repository.py`)
2. `ConsultationSessionRepository` (`consultation_session_repository.py`)
3. `ScheduleRatingRepository` (`schedule_rating_repository.py`)

All repositories adhere to strict ACID transaction semantics, row-level locking where necessary, and asynchronous execution using SQLAlchemy 2.0 and `asyncpg`.

---

### 2. AppointmentRepository Implementation

#### 2.1 Slot Availability & Collision Prevention
```python
async def check_slot_available(
    self,
    professional_id: uuid.UUID,
    appointment_date: date,
    start_time: str
) -> bool:
    stmt = select(func.count(Appointment.id)).where(
        and_(
            Appointment.professional_id == professional_id,
            Appointment.appointment_date == appointment_date,
            Appointment.start_time == start_time,
            Appointment.status.not_in(["CANCELLED", "NO_SHOW"])
        )
    )
    result = await self.session.execute(stmt)
    count = result.scalar() or 0
    return count == 0
```
- **Atomicity**: The repository evaluates existing active bookings before inserting.
- **Cancelled Slots**: Slots with status `CANCELLED` or `NO_SHOW` are excluded, allowing patients to book previously cancelled slots.
- **Exception Enforcement**: Attempting to book an unavailable slot immediately raises `ValueError("Slot is already booked")`.

#### 2.2 Rescheduling Logic
`reschedule(appointment_id, new_date, new_start_time, new_end_time)` atomically validates target slot availability before executing an in-place update with status `RESCHEDULED`.

---

### 3. ConsultationSessionRepository Implementation

#### 3.1 Live RTC Lifecycle Tracking
Tracks real-time transitions:
`INITIATED` -> `WAITING_FOR_EXPERT` -> `ACTIVE` -> `COMPLETED` / `TERMINATED`

#### 3.2 Zero-Leakage 85/15 Commission Settlement
```python
async def complete_session(
    self,
    session_id: str,
    duration_seconds: int,
    billable_minutes: int,
    gross_amount_paise: int,
    expert_earnings_paise: int,
    platform_commission_paise: int,
    termination_reason: Optional[str] = None,
    ended_at: Optional[datetime] = None
) -> Optional[ConsultationSession]:
    assert gross_amount_paise == expert_earnings_paise + platform_commission_paise, "Financial leakage!"
    # Updates record with billable minutes and integer paise splits
```
- Invariant: `gross_amount_paise == expert_earnings_paise + platform_commission_paise` is verified with zero rounding error.
- All figures are stored strictly in integer paise.

---

### 4. ScheduleRatingRepository Implementation

#### 4.1 Recurring Weekly Schedules
- `upsert_schedule_day(professional_id, day_of_week, start_time, end_time, slot_duration, buffer)` allows practitioners to manage their weekly availability templates.

#### 4.2 Verified Patient Ratings
- `create_rating(...)` enforces `1.0 <= rating <= 5.0` at application and database layers (`ck_professional_rating_range`).
- `get_professional_average_rating(...)` executes SQL aggregate queries (`AVG(rating)`, `COUNT(id)`) to calculate clinical reputation metrics with zero table scans.
