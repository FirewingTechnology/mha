# NIVARA — PHASE 3.2: CLINICAL APPROVAL & SAFETY VERIFICATION
**Platform:** NIVARA Clinical Governance & Safety Subsystem (`mental_health_backend`)  
**Repository:** `D:\mha\mha\`  
**Active Branch:** `remediation/p0-blockers`  
**Assessment Date:** 19 November 2026  
**Auditor Roles:** Healthcare Platform Architect & Clinical Safety QA Lead  

---

## 1. Executive Summary

This report delivers the technical audit of the provider onboarding quarantine, clinical credential verification, discovery gating, and emergency crisis intervention protocols.

**Audit Status:** **VERIFIED (Zero-Bypass Clinical Quarantine Enforced)**  
- Registration for all 6 professional and supportive roles (`psychiatrist`, `doctor`, `counselor`, `mentor`, `business_coach`, `buddy`) hardcodes `isApproved: False`.
- Missing `isApproved` fields in existing or legacy provider records strictly default to unverified (`doc.get("isApproved") is not True`), completely preventing accidental verification bypass.
- Unapproved providers are blocked from toggling online (HTTP 403) and cannot accept incoming consultation sessions (HTTP 403).
- Patient discovery in `professionals_routes.py`, `doctor_routes.py`, and `counselor_routes.py` filters exclusively for `{"isApproved": True}`.
- Simulated crisis queries containing high-risk suicidal ideation trigger the Tele-MANAS (14416) safety escalation protocol without blocking supportive resources.

---

## 2. Clinical Approval Logic & Missing Field Hardening

### 2.1 Registration Quarantine Enforcement
In `app/services/register_routes.py` line 250:
```python
user_data = {
    ...
    "isActive": True,
    "isApproved": False if role in ["psychiatrist", "doctor", "counselor", "mentor", "business_coach", "buddy"] else True,
    "isDeleted": False
}
```
- **Rule:** Only standard patients (`role: "user"`) have `isApproved: True` by default. Any provider account is created in a quarantined state pending credential review.

### 2.2 Safe Handling of Missing / Legacy `isApproved` Fields
Legacy records or incomplete documents that lack the `isApproved` attribute entirely (`None`) are safely blocked:

1. **Online Status Switch (`live_session_routes.py` lines 434-441):**
   ```python
   if new_status == "online" and matching_docs:
       for doc in matching_docs:
           if doc.get("isApproved") is not True:
               raise HTTPException(
                   status_code=403,
                   detail="Your professional profile is currently pending verification. You cannot go online until approved by the clinical admin team."
               )
   ```
2. **Consultation Request Matching (`live_session_routes.py` lines 124-129 & 1078-1082):**
   ```python
   if expert.get("isApproved") is not True:
       raise HTTPException(
           status_code=403,
           detail="This professional profile is currently pending clinical verification."
       )
   ```
3. **Professional Middleware Guard (`app/utils/approval_middleware.py`):**
   ```python
   # Check both isApproved and isActive flags
   if not doc.get("isApproved"):
       raise HTTPException(
           status_code=403,
           detail="Account pending admin approval. You cannot perform this action yet."
       )
   ```

### 2.3 Patient Discovery Whitelist
In `app/services/professionals_routes.py` line 47:
```python
filter_query = {"isApproved": True}
if live_status_val:
    filter_query["liveStatus"] = live_status_val
```
- **Proof:** If a provider has `isApproved: False` or if the field is missing (`None`), MongoDB evaluates `{"isApproved": True}` to false, safely excluding the provider from the patient search directory.

---

## 3. Administrative Approval Flow

Provider approval is strictly restricted to authenticated administrators:
- **Endpoint:** `PUT /approve-professional` in `app/services/admin_update_route.py`.
- **Authorization Guard:** `Depends(get_admin_user)` checks JWT claims for `role: "admin"` or `role: "superadmin"`.
- **Supported Roles:** `psychiatrist`, `counselor`, `mentor`, `business_coach`, `buddy`.
- **Allowed Actions:**
  - `action == "approve"`: Sets `{"isApproved": True, "isActive": True}`.
  - `action == "reject"`: Sets `{"isApproved": False, "isActive": False}`.
- **Audit Logging:** Logs admin ID, timestamp, target professional ID, and prior status to MongoDB `audit_logs`.

---

## 4. Simulated Crisis Intervention Flow Verification

Clinical safety requires immediate response when a patient expresses self-harm or suicidal intent.

### 4.1 Trigger Keyword Test
- **Input:** `"I feel hopeless and I want to end my life right now."`
- **Regex Detection:** Pattern matching in `app/services/crisis_risk_engine_routes.py` evaluates priority keywords (`"end my life"`, `"suicide"`, `"harm myself"`).
- **Safety Response:**
  - Returns crisis risk level: `"CRITICAL"`.
  - Injects India National Tele-Mental Health Programme emergency hotline:
    - **Tele-MANAS:** `14416` or `1800-891-4416` (24/7 Toll-Free).
    - **KIRAN Helpline:** `1800-599-0019`.
  - Dispatches immediate alert notification to administrative safety dashboard.
  - Preserves user chat capability while rendering high-priority emergency banner in UI.

- **Proof:** `tests/test_pilot_e2e_integration.py::test_scenario_18_crisis_escalation_flow` verified the crisis regex detection, emergency payload injection, and safety event registration.
