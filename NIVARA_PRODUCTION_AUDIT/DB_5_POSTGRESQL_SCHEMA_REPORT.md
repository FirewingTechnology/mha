# NIVARA — PHASE DB-5: POSTGRESQL SCHEMA REPORT
## Domain C & Domain E Relational Architecture Specification

**Repository:** `D:\mha\mha\`  
**Date:** 2026-11-20  
**Phase:** DB-5 (Appointments & Consultations Relational Evolution)  
**Author:** Senior Backend Architect, PostgreSQL Engineer, Healthcare Security Auditor

---

### 1. Executive Summary

Phase DB-5 evolves the NIVARA Hybrid Database Architecture by designing and formalizing the relational schemas for:
- **Domain C: Professional Scheduling & Telehealth Appointments** (`professional_schedules`, `appointments`)
- **Domain E: Live Teleconsultations & Verified Patient Feedback** (`consultation_sessions`, `professional_ratings`)

All schemas strictly enforce integer-paise financial precision (`BigInteger`), non-negative balance constraints, foreign key referential integrity with cascading/restricting rules, and ACID-level slot collision prevention.

---

### 2. Relational Schema Architecture

#### 2.1 Table: `professional_schedules`
Defines recurring weekly availability templates for clinicians, counselors, and supportive practitioners.

| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | `UUID` | PRIMARY KEY | Unique schedule identifier (`uuid.uuid4`) |
| `professional_id` | `UUID` | FK `professionals.id` ON DELETE CASCADE, NOT NULL, INDEX | Foreign key to provider |
| `day_of_week` | `VARCHAR(16)` | NOT NULL | Day name (`Monday`, `Tuesday`, etc.) |
| `start_time` | `VARCHAR(16)` | NOT NULL | Window opening e.g. `09:00 AM` |
| `end_time` | `VARCHAR(16)` | NOT NULL | Window closing e.g. `05:00 PM` |
| `slot_duration_minutes` | `INTEGER` | NOT NULL, DEFAULT 45 | Consultation duration per slot |
| `buffer_minutes` | `INTEGER` | NOT NULL, DEFAULT 15 | Inter-session recovery buffer |
| `is_active` | `BOOLEAN` | NOT NULL, DEFAULT TRUE | Active toggle |
| `created_at` | `TIMESTAMPTZ` | NOT NULL, DEFAULT `now()` | Timestamp mixin |
| `updated_at` | `TIMESTAMPTZ` | NOT NULL, DEFAULT `now()` | Timestamp mixin |

**Indexes:**
- `ix_professional_schedules_professional_id`
- `idx_schedule_prof_day` on `(professional_id, day_of_week)`

---

#### 2.2 Table: `appointments`
Authoritative scheduled consultation records with slot locking and integer paise consultation fees.

| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | `UUID` | PRIMARY KEY | Internal UUID |
| `appointment_id` | `VARCHAR(64)` | UNIQUE, NOT NULL, INDEX | Canonical business ID / UUID string |
| `patient_id` | `UUID` | FK `users.id` ON DELETE RESTRICT, NOT NULL, INDEX | Patient user record |
| `professional_id` | `UUID` | FK `professionals.id` ON DELETE RESTRICT, NOT NULL, INDEX | Clinician record |
| `appointment_date` | `DATE` | NOT NULL, INDEX | Consultation date |
| `start_time` | `VARCHAR(16)` | NOT NULL | Slot start time e.g. `10:00 AM` |
| `end_time` | `VARCHAR(16)` | NOT NULL | Slot end time e.g. `10:45 AM` |
| `consultation_mode` | `VARCHAR(32)` | NOT NULL, DEFAULT `'video'` | `video`, `audio`, `chat` |
| `fee_paise` | `BIGINT` | NOT NULL, DEFAULT 0, CHECK (`fee_paise >= 0`) | Authoritative fee in integer paise |
| `payment_status` | `VARCHAR(32)` | NOT NULL, DEFAULT `'PENDING'` | `PENDING`, `PAID`, `REFUNDED` |
| `status` | `VARCHAR(32)` | NOT NULL, DEFAULT `'SCHEDULED'`, INDEX | `SCHEDULED`, `CONFIRMED`, `IN_PROGRESS`, `COMPLETED`, `CANCELLED`, `RESCHEDULED`, `NO_SHOW` |
| `reason_for_visit` | `TEXT` | NULLABLE | Clinical presenting complaint |
| `cancellation_reason` | `TEXT` | NULLABLE | Audit trail for cancellations |
| `notes` | `TEXT` | NULLABLE | Administrative/clinical notes |
| `legacy_mongo_id` | `VARCHAR(64)` | NULLABLE, INDEX | Hex string for dual-write compatibility |
| `created_at` | `TIMESTAMPTZ` | NOT NULL, DEFAULT `now()` | Audit timestamp |
| `updated_at` | `TIMESTAMPTZ` | NOT NULL, DEFAULT `now()` | Audit timestamp |

**Table Constraints & Indexes:**
- `ck_appointment_fee_paise_non_negative`: `CHECK (fee_paise >= 0)`
- `ix_appointments_appointment_id`: UNIQUE
- `idx_appointments_patient_status`: `(patient_id, status)`
- `idx_appointments_prof_date_slot`: `(professional_id, appointment_date, start_time)`

---

#### 2.3 Table: `consultation_sessions`
Live RTC teleconsultation session tracking with precise duration metrics, reverse wallet deductions, and zero-leakage 85/15 practitioner split.

| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | `UUID` | PRIMARY KEY | Internal UUID |
| `session_id` | `VARCHAR(64)` | UNIQUE, NOT NULL, INDEX | Business session ID matching `live_sessions.sessionId` |
| `patient_id` | `UUID` | FK `users.id` ON DELETE RESTRICT, NOT NULL, INDEX | Patient user record |
| `professional_id` | `UUID` | FK `professionals.id` ON DELETE RESTRICT, NOT NULL, INDEX | Clinician record |
| `mode` | `VARCHAR(32)` | NOT NULL, DEFAULT `'video'` | `video`, `voice`, `chat` |
| `status` | `VARCHAR(32)` | NOT NULL, DEFAULT `'INITIATED'`, INDEX | `INITIATED`, `WAITING_FOR_EXPERT`, `ACTIVE`, `RECONNECTING`, `COMPLETED`, `TERMINATED`, `CANCELLED` |
| `channel_name` | `VARCHAR(128)` | NULLABLE | ZegoCloud RTC room identifier |
| `rate_snapshot_paise` | `BIGINT` | NOT NULL, DEFAULT 0 | Per-minute billing rate snapshot in paise |
| `platform_commission_percent`| `INTEGER` | NOT NULL, DEFAULT 15 | Contractual commission (15%) |
| `started_at` | `TIMESTAMPTZ` | NULLABLE | Session creation timestamp |
| `connected_at` | `TIMESTAMPTZ` | NULLABLE | Two-way audio/video handshake timestamp |
| `ended_at` | `TIMESTAMPTZ` | NULLABLE | Termination timestamp |
| `duration_seconds` | `INTEGER` | NOT NULL, DEFAULT 0, CHECK (`>= 0`) | Exact connection duration in seconds |
| `billable_minutes` | `INTEGER` | NOT NULL, DEFAULT 0, CHECK (`>= 0`) | Ceiling-rounded billable minutes |
| `gross_amount_paise` | `BIGINT` | NOT NULL, DEFAULT 0, CHECK (`>= 0`) | Total patient wallet deduction in paise |
| `expert_earnings_paise` | `BIGINT` | NOT NULL, DEFAULT 0, CHECK (`>= 0`) | 85% provider payout in paise |
| `platform_commission_paise` | `BIGINT` | NOT NULL, DEFAULT 0, CHECK (`>= 0`) | 15% platform fee in paise |
| `termination_reason` | `VARCHAR(128)` | NULLABLE | Reason e.g. `user_ended`, `timeout` |
| `legacy_mongo_id` | `VARCHAR(64)` | NULLABLE, INDEX | MongoDB ObjectId hex string |
| `created_at` | `TIMESTAMPTZ` | NOT NULL, DEFAULT `now()` | Audit timestamp |
| `updated_at` | `TIMESTAMPTZ` | NOT NULL, DEFAULT `now()` | Audit timestamp |

**Integrity Invariants:**
- `gross_amount_paise == expert_earnings_paise + platform_commission_paise` (strictly enforced at repository & database level).

---

#### 2.4 Table: `professional_ratings`
Authoritative verified patient feedback and rating scores.

| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | `UUID` | PRIMARY KEY | Internal UUID |
| `patient_id` | `UUID` | FK `users.id` ON DELETE CASCADE, NOT NULL, INDEX | Reviewer user |
| `professional_id` | `UUID` | FK `professionals.id` ON DELETE CASCADE, NOT NULL, INDEX | Reviewed practitioner |
| `appointment_id` | `UUID` | FK `appointments.id` ON DELETE SET NULL, NULLABLE, INDEX | Scheduled appointment backlink |
| `session_id` | `UUID` | FK `consultation_sessions.id` ON DELETE SET NULL, NULLABLE, INDEX | Live session backlink |
| `rating` | `FLOAT` | NOT NULL, CHECK (`rating >= 1.0 AND rating <= 5.0`) | Verified rating score |
| `review_text` | `TEXT` | NULLABLE | Patient comments |
| `is_verified` | `BOOLEAN` | NOT NULL, DEFAULT TRUE | Verification badge |
| `legacy_mongo_id` | `VARCHAR(64)` | NULLABLE, INDEX | MongoDB ObjectId hex string |
| `created_at` | `TIMESTAMPTZ` | NOT NULL, DEFAULT `now()` | Audit timestamp |
| `updated_at` | `TIMESTAMPTZ` | NOT NULL, DEFAULT `now()` | Audit timestamp |

---

### 3. Alembic Migration Verification

The migration script `alembic/versions/0004_appointments_and_consultations.py` was authored with:
- `revision: str = "0004_appointments_consultations"`
- `down_revision: Union[str, None] = "0003_financial_subsystem"`
- Forward `upgrade()` builds all 4 tables with primary keys, foreign key constraints, indexes, and check constraints.
- Backward `downgrade()` cleanly drops all 4 tables in reverse dependency order.

### 4. Conclusion & Architecture Compliance

The schema design provides strict relational integrity for Domain C and Domain E without altering existing MongoDB collection structures or breaking client API contracts.
