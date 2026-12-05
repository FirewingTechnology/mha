# PHASE 11 — BACKEND P1 REMEDIATION REPORT

## 1. Legacy 80/20 Commission Logic Remediation
Replaced legacy 80/20 float splits with canonical **85/15 integer-paise** calculations (ensuring `professional_earnings + platform_commission == gross_amount`):
- `mental_health_backend/app/services/ping_engine.py` (L96–100)
- `mental_health_backend/app/services/counselor_earning.py` (L66–78)
- `mental_health_backend/app/services/doctor_earning.py` (L56–68)
- `mental_health_backend/app/services/live_session_routes.py` (L801: fixed `int(round(...))` integer-paise conversion)

## 2. Professional Approval Middleware Hardening
- Hardened `mental_health_backend/app/utils/approval_middleware.py` (`check_professional_approval`):
  - Normalizes `role.lower()`
  - Enforces `isApproved is True` (rejects `False` and missing/`None` approval fields)
  - Preserves patient and authorized admin access
- Wired `Depends(check_professional_approval)` into:
  - `mental_health_backend/app/services/appointment_routes.py` (`update_status`)
  - `mental_health_backend/app/services/prescription_routes.py` (`create_prescription`, `update_prescription`, `delete_prescription`)
  - `mental_health_backend/app/services/doctor_availability_routes.py`
  - `mental_health_backend/app/services/counselor_availability_routes.py`
  - `mental_health_backend/app/services/googlemeet_routes.py`

## 3. Verification
- Targeted Phase 11 regression suite (`tests/test_phase11_p1_remediation.py`): `3 passed, 6 warnings in 73.09s` (exit `0`).
- Full backend suite (`python -m pytest tests/ -q --tb=short`): `138 passed, 4 skipped, 6 warnings in 80.17s` (exit `0`).
  - Note: 4 tests skipped (requiring external `LIVE_POSTGRES_URL`).
