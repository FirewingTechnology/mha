# NIVARA — PHASE DB-6: TEST REPORT
## Staging Cutover Test Suite & Full System Regression Audit

**Repository:** `D:\mha\mha\`  
**Date:** 2026-11-20  
**Phase:** DB-6  
**Author:** Test Automation Lead, QA Release Architect

---

### 1. Test Suite Summary

Phase DB-6 adds `tests/test_postgres_cutover_reconciliation.py` (6 tests) and re-verifies all 32 core PostgreSQL integration tests.

| Test Suite File | Tests | Passed | Failed | Duration |
|---|---|---|---|---|
| `test_postgres_cutover_reconciliation.py` | 6 | 6 | 0 | 1.64s |
| `test_postgres_appointments_consultations.py` | 9 | 9 | 0 | 1.80s |
| `test_postgres_financial_subsystem.py` | 8 | 8 | 0 | 1.10s |
| `test_postgres_dual_write.py` | 9 | 9 | 0 | 1.19s |
| **CORE POSTGRES SUITES TOTAL** | **32** | **32** | **0** | **5.73s (100% PASS)** |

---

### 2. DB-6 Specific Test Results

1. `test_etl_appointments_consultations_pipeline`:
   - Validates extraction of appointments, live sessions, and reviews.
   - Verifies integer paise currency conversions (`1500.0` -> `150000` paise).
   - Confirms exact 85/15 commission split (`25000` -> `21250` + `3750`).
   - Result: **PASSED**.

2. `test_etl_idempotency_prevents_duplicate_records`:
   - Validates that consecutive ETL runs skip already existing records without throwing integrity violations.
   - Result: **PASSED**.

3. `test_cross_domain_reconciliation_zero_discrepancy`:
   - Tests cross-domain audit when both datastores match.
   - Result: 5/5 domains passed, 0 paise discrepancy, verdict `PASSED_FOR_CUTOVER`.
   - Result: **PASSED**.

4. `test_cross_domain_reconciliation_detects_discrepancy`:
   - Introduces a simulated ₹50.00 (5,000 paise) mismatch.
   - Verifies that reconciliation flags failure and sets verdict to `BLOCKED_DISCREPANCY_FOUND`.
   - Result: **PASSED**.

5. `test_cutover_state_machine_and_rollback`:
   - Exercises transition through `SHADOW_DUAL_WRITE` -> `DRY_RUN_READ_POSTGRES` -> `POSTGRES_AUTHORITATIVE`.
   - Tests `trigger_emergency_rollback()` and verifies instantaneous revert to MongoDB primary with incremented telemetry counter.
   - Result: **PASSED**.

6. `test_dual_read_routing_and_transparent_fallback`:
   - Tests dual-read routing: PostgreSQL served when row exists (`source: postgres`); transparent MongoDB fallback when row is missing (`source: mongo_fallback`).
   - Result: **PASSED**.
