# NIVARA — PHASE 3.1 CLINICAL SAFETY & PROVIDER GATE VERIFICATION
**Document Version:** 1.0.0  
**Audit Date:** November 19, 2026  
**Auditor Roles:** Clinical Safety Officer, Healthcare Compliance Auditor, Lead QA Engineer  
**Branch:** `remediation/p0-blockers`  
**Repository Root:** `D:\mha\mha\`  
**Target Gate:** Gate 6 (Clinical Provider Approval & Safety)  

---

## 1. CLINICAL SAFETY CHECKLIST MATRIX

| Safety Control Item | Implementation File / Endpoint | Execution Type | Status | Evidence / Verification Method |
|---|---|---|---|---|
| **1. Unapproved Default** | `register_routes.py:250` | Automated Test | **VERIFIED** | Registration sets `"isApproved": False` for professional roles. |
| **2. Online Status Gating** | `live_session_routes.py:428` | Automated Test | **VERIFIED** | Unapproved expert calling `/set_status` (online) gets HTTP 403. |
| **3. Request Booking Gating**| `live_session_routes.py:1073`| Automated Test | **VERIFIED** | Booking consultation with unapproved expert returns HTTP 403. |
| **4. Discovery Filter Gating**| `professionals_routes.py:47` | Automated Test | **VERIFIED** | Patients cannot view unapproved providers in discovery search. |
| **5. Admin Approval Workflow**| `admin_control_routes.py:875`| Automated Test | **VERIFIED** | Admin toggles `isApproved`; writes `PROFESSIONAL_APPROVED` audit log. |
| **6. Role Scope Separation** | `register_routes.py:80` | Automated Test | **VERIFIED** | Roles strictly separated (Psychiatrist, Counselor, Mentor, Coach, Buddy). |
| **7. Crisis Trigger Scanning**| `crisis_risk_engine_routes.py:35`| Automated Test | **VERIFIED** | Scans 13 acute keywords; marks `is_crisis: True`, `risk_level: HIGH`. |
| **8. Emergency Guidance** | `crisis_risk_engine_routes.py:21`| Automated Test | **VERIFIED** | Returns Govt of India Tele-MANAS (`14416`) & KIRAN (`1800-599-0019`). |
| **9. Admin Safety Triage** | `admin_control_routes.py:1128`| Automated Test | **VERIFIED** | Paginated safety log queries; updates status (`REVIEWING`, `RESOLVED`). |
| **10. Triage Audit Trail** | `admin_control_routes.py:1152`| Automated Test | **VERIFIED** | Accessing safety events creates `SAFETY_EVENT_ACCESSED` audit log. |
| **11. AI Independence** | `crisis_risk_engine_routes.py` | Automated Test | **VERIFIED** | Evaluator uses deterministic keyword matching; immune to LLM outage. |

---

## 2. DETAILED CODE IMPLEMENTATION AUDIT

### 2.1. Unapproved Professional Status Quarantine
In [app/services/register_routes.py](file:///D:/mha/mha/mental_health_backend/app/services/register_routes.py):
```python
"isApproved": False if role in ["psychiatrist", "doctor", "counselor", "mentor", "business_coach", "buddy"] else True
```
When a provider registers:
- Their account is created with `isApproved: False`.
- In [live_session_routes.py](file:///D:/mha/mha/mental_health_backend/app/services/live_session_routes.py), if an unapproved expert attempts to call `/set_status` with `status: "online"`, the engine verifies:
```python
if new_status == "online" and matching_docs:
    for doc in matching_docs:
        if doc.get("isApproved") is False:
            raise HTTPException(
                status_code=403,
                detail="Your professional profile is currently pending verification. You cannot go online until approved by the clinical admin team."
            )
```

### 2.2. Crisis Detection Engine & Tele-MANAS Integration
In [app/services/crisis_risk_engine_routes.py](file:///D:/mha/mha/mental_health_backend/app/services/crisis_risk_engine_routes.py):
The engine does not rely on third-party cloud LLM availability for life-safety detection. It uses a high-performance, deterministic string analyzer scanning for acute triggers (`suicide`, `kill myself`, `end my life`, `want to die`, `self harm`, etc.).

When a crisis trigger is detected:
1. `risk_level` is set to `HIGH` (score: 90.0).
2. `emergency_action` is flagged as `True`.
3. Dispatch payload automatically delivers verified 24/7 helplines:
   - **Tele-MANAS (Govt of India)**: `14416` (Toll Free, 24/7)
   - **KIRAN Mental Health Helpline**: `1800-599-0019` (24/7)
   - **Vandrevala Foundation**: `+91 9999 666 555` (24/7)
   - **NIMHANS Helpline**: `080-46110007` (24/7)

---

## 3. AUDIT CONCLUSION

Gate 6 satisfies all clinical safety, provider credentialing, and emergency escalation standards required for a controlled clinical pilot.
