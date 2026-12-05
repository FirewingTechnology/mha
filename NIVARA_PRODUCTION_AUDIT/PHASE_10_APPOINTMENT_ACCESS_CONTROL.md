# Phase 10 — Appointment Access Control (Stage 4)

**File Modified:** `mental_health_backend/app/services/appointment_routes.py`

## Changes Implemented

1. **Restored Mandatory Auth:**
   - Restored `current_user: dict = Depends(require_roles(['admin', "counselor", "psychiatrist", "doctor", "user"]))` on `reschedule_appointment` (`PUT /api/appointments/{appointment_id}/reschedule`) and `delete_appointment` (`DELETE /api/appointments/{appointment_id}`).
2. **Participant & Admin Ownership Enforcement (`_ensure_appointment_access`):**
   - Enforced on `get_appointment_by_id`, `update_status` (`allow_patient=False`), `reschedule_appointment`, and `delete_appointment`, returning `403` for unrelated patients or professionals.
3. **Slot Collision & Dual-Write on Reschedule:**
   - `reschedule_appointment` now checks active conflicting appointments for the same professional/date/startTime (`409 Conflict`) and triggers `dual_write_manager.sync_appointment_status(..., "RESCHEDULED")`.

## Verification
- `test_appointment_reschedule_and_delete_require_auth_and_ownership`: **PASSED**
