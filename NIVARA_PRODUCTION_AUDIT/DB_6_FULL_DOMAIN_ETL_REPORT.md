# NIVARA — PHASE DB-6: FULL DOMAIN ETL REPORT
## Historical Data Extraction, Transformation & Loading Specifications

**Repository:** `D:\mha\mha\`  
**Date:** 2026-11-20  
**Phase:** DB-6  
**Author:** Lead Data Migration Engineer, Backend Systems Architect

---

### 1. ETL Architecture & Pipeline Components

The complete historical migration framework consists of two complementary pipelines:
1. `app/db/etl/mongo_to_postgres.py` — Domain A (Identity) & Domain B (Professionals)
2. `app/db/etl/etl_appointments_consultations.py` — Domain C (Appointments/Schedules) & Domain E (Sessions/Ratings)

---

### 2. Transformation Logic & Legacy Key Preservation

```
+-----------------------------------+        +-----------------------------------+
|          MongoDB Document         |        |         PostgreSQL Record         |
+-----------------------------------+        +-----------------------------------+
| _id: "60a1b9ffccb543ac85134f01"   | -----> | id: 3fa85f64-... (UUIDv4 PK)      |
| patientId: "MHA-P-10023"          |        | legacy_mongo_id: "60a1b9ff..."    |
| doctorId: "MHA-D-40012"           |        | patient_id: <User UUID>           |
| consultationFee: 1500.0 (Float)   |        | professional_id: <Prof UUID>      |
|                                   |        | fee_paise: 150000 (BigInteger)    |
+-----------------------------------+        +-----------------------------------+
```

#### Invariants Enforced:
1. **Legacy ID Tracking**: All imported rows preserve their original MongoDB hex string in `legacy_mongo_id` with a database index.
2. **Idempotency**: Repeated execution of `run_consultations_etl()` queries `legacy_mongo_id` and canonical business IDs (`appointment_id`, `session_id`). Existing rows are reported as `skipped` without duplicate inserts.
3. **Integer Currency Conversion**: All monetary amounts (`totalAmount`, `consultationFee`, `ratePerMinute`) convert to exact integer paise via `int(round(float(val) * 100))`.

---

### 3. Execution Verification Evidence

In automated test `tests/test_postgres_cutover_reconciliation.py::test_etl_appointments_consultations_pipeline`:
- Extracted 1 appointment, 1 live session, 1 review.
- Transformed float rupees to integer paise (`1500.0` -> `150000` paise).
- Applied 85/15 commission split (`25000` paise -> `21250` provider payout, `3750` platform commission).
- Verified zero remainder leakage: `21250 + 3750 == 25000`.
- Verified idempotency in `test_etl_idempotency_prevents_duplicate_records` (0 duplicates created, 100% skipped on second run).
