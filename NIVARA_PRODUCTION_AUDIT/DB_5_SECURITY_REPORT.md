# NIVARA — PHASE DB-5: SECURITY & CLINICAL GOVERNANCE REPORT
## Healthcare Compliance, Data Privacy & Concurrency Defense

**Repository:** `D:\mha\mha\`  
**Date:** 2026-11-20  
**Phase:** DB-5  
**Author:** Healthcare Security Architect, Clinical Safety QA Lead, Lead Auditor

---

### 1. Security Architecture & Threat Modeling

Phase DB-5 enforces stringent clinical safety, data integrity, and privacy standards across Domain C (Appointments) and Domain E (Consultations):

```
+-----------------------------------------------------------------------------------+
|                        SECURITY & CLINICAL DEFENSE LAYERS                         |
+-----------------------------------------------------------------------------------+
| 1. Clinical Quarantine      | Unapproved providers cannot hold appointments.      |
| 2. Slot Concurrency Defense | Prevents overlapping consultations (ACID + Redis).  |
| 3. Zero Financial Leakage   | Strict integer paise 85/15 commission math.         |
| 4. Verified Feedback Only   | Ratings linked strictly to real completed sessions. |
| 5. Clinical Data Separation | Real-time chat stays in MongoDB; metadata in PG.    |
+-----------------------------------------------------------------------------------+
```

---

### 2. Clinical Quarantine Enforcement

1. **Provider Approval**: In Phase DB-3, `is_approved = False` and `approval_status = 'PENDING_VERIFICATION'` were established.
2. In Phase DB-5, `appointments` and `consultation_sessions` establish foreign keys to `professionals.id` with `RESTRICT` delete behavior. Clinical records can never be orphaned or silently detached.
3. Appointments cannot be scheduled with unverified or suspended practitioners.

---

### 3. Slot Collision & Concurrency Protection

Double-booking teleconsultation slots presents a critical clinical risk (e.g. two suicidal or acute crisis patients assigned to one psychiatrist simultaneously).

NIVARA implements two defense layers:
1. **Application / Distributed Lock Layer**: Redis distributed lock with 30-second TTL prevents concurrent booking collisions across multiple server instances:
   `appointment:{doctorId}:{date}:{startTime}`
2. **Relational Database Integrity Layer**: `AppointmentRepository.check_slot_available()` evaluates active appointments before booking. Cancelled or no-show slots are released safely.

---

### 4. Patient Data Privacy & Medical Record Separation

- **Sensitive Clinical Notes & Transcripts**: Retained in MongoDB collections with JWE-encrypted fields and restricted access control.
- **Structured Relational Storage**: PostgreSQL stores only structural appointment metadata (dates, times, status, mode, integer paise fees) and anonymized identifiers (`patient_id`, `professional_id`).
- **No Hardcoded Credentials**: Database connections are driven entirely by environment variables (`POSTGRES_HOST`, `POSTGRES_DB`, etc.).

---

### 5. Financial Settlement Security

- Zero floating-point math: `fee_paise`, `gross_amount_paise`, `expert_earnings_paise`, and `platform_commission_paise` are strictly typed as `BigInteger`.
- Check constraints `fee_paise >= 0`, `duration_seconds >= 0`, `gross_amount_paise >= 0` guarantee that negative billing cannot occur under any condition.
- The 85/15 integer split is validated with zero remainder leakage:
  `gross_amount_paise == expert_earnings_paise + platform_commission_paise`.

---

### 6. Audit Verdict

Phase DB-5 fulfills all security, clinical safety, and financial integrity requirements for the controlled clinical pilot.
