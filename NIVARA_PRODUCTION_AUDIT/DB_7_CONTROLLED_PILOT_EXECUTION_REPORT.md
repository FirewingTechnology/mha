# NIVARA — PHASE DB-7: CONTROLLED PILOT EXECUTION REPORT
## 10-Patient Pilot Cohort Simulation & Clinical Telehealth Telemetry

**Repository:** `D:\mha\mha\`  
**Date:** 2026-11-23  
**Phase:** DB-7  
**Author:** Clinical Safety QA Lead, Senior Teleconsultation Systems Engineer

---

### 1. Cohort Specification & Simulation Scope

The Phase DB-7 controlled pilot test executed an end-to-end clinical workflow simulating 10 distinct patients and 3 approved practitioners (Psychiatrist, Counselor, Mentor) under authoritative PostgreSQL primary mode:

```
+---------------------------------------------------------------------------------+
|                         PILOT COHORT ARCHITECTURE                               |
+---------------------------------------------------------------------------------+
| Patients (10):     MHA-PILOT-P01 through MHA-PILOT-P10                          |
| Practitioners (3): MHA-DOC-001 (Psychiatrist), MHA-DOC-002 (Counselor),          |
|                    MHA-DOC-003 (Mentor)                                         |
| Wallet Funding:    ₹2,000.00 (200,000 paise) per patient                        |
| Appointments:      10 Scheduled consultations with unique time slots             |
| Live Sessions:     5 Completed 20-minute RTC teleconsultations (₹500.00 gross)  |
| Settlement:        ₹425.00 (85%) provider earnings + ₹75.00 (15%) platform fee  |
| Feedback:          5 Verified 5.0-star patient reviews                          |
+---------------------------------------------------------------------------------+
```

---

### 2. Execution Findings

#### 2.1 Identity & User Profiles
- 10 patient user entities created with unique UUIDs and custom business IDs.
- Materialized wallets initialized in integer paise (`200,000` paise).
- Inverse sync mirrored all 10 profiles and initial deposits to MongoDB shadow collections with 0 errors.

#### 2.2 Clinical Scheduling & Slot Collision Defense
- 10 distinct appointment slots scheduled across the 3 practitioners.
- All slot reservations evaluated by `AppointmentRepository.check_slot_available()`; zero collision events.
- All appointments mirrored to MongoDB `appointments` collection.

#### 2.3 Live Teleconsultations & Financial Settlement
- 5 live sessions executed through the full lifecycle: `INITIATED` -> `ACTIVE` -> `COMPLETED`.
- Session duration: 1,200 seconds (20 billable minutes) each.
- Gross deduction: ₹500.00 (50,000 paise).
- Provider payout: ₹425.00 (42,500 paise, 85%).
- Platform commission: ₹75.00 (7,500 paise, 15%).
- **Financial Invariant**: `50,000 == 42,500 + 7,500` strictly verified with zero remainder leakage.

#### 2.4 Patient Ratings & Clinical Governance
- 5 patient ratings submitted and verified against completed consultation sessions.
- Ratings recorded with valid numerical scores (`5.0`), passing check constraints.

Execution evidence: Automated test `tests/test_postgres_pilot_cutover.py::test_controlled_pilot_10_patient_cohort_simulation` (**PASSED**).
