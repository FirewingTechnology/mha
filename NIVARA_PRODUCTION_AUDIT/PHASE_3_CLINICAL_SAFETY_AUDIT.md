# NIVARA — PHASE 3 CLINICAL SAFETY & PROVIDER VERIFICATION AUDIT
**Document Version:** 1.0.0  
**Audit Date:** November 19, 2026  
**Auditor Roles:** Healthcare Technology Architect, Clinical Safety Officer, Medico-Legal Auditor  
**Branch:** `remediation/p0-blockers`  
**Repository Root:** `D:\mha\mha\`  
**Compliance Standards:** Mental Healthcare Act (India) 2017, Telemedicine Practice Guidelines (NMC/MCI), DISHA, ISO 27799  

---

## 1. CLINICAL SAFETY PHILOSOPHY & REGULATORY CONTEXT

In a digital mental-health teleconsultation platform, software reliability directly impacts patient life safety. The platform must distinguish between distinct provider scopes of practice:
1. **Psychiatrists**: Licensed medical doctors (MBBS + MD/DNB Psychiatry) authorized to diagnose disorders, prescribe Schedule H psychiatric medications, and treat severe mental illness.
2. **Clinical Psychologists**: RCI-licensed professionals (M.Phil / Psy.D Clinical Psychology with CRR registration) authorized to administer psychological assessments and deliver structured psychotherapy.
3. **Counselors & Therapists**: Qualified mental health professionals providing supportive counseling, CBT, and emotional guidance (non-prescriptive).
4. **Mentors & Business Coaches**: Non-clinical practitioners providing personal growth, executive performance, and career guidance.
5. **Peer Support Buddies**: Non-clinical lived-experience peer listeners providing empathetic support.

---

## 2. DETAILED CLINICAL SAFETY FINDINGS & CODE VERIFICATIONS

---

### Finding 2.1: Gating Unverified Professionals from Patient Consultation
- **Source File & Function**: 
  - [app/services/register_routes.py](file:///D:/mha/mha/mental_health_backend/app/services/register_routes.py) -> `register_user`
  - [app/services/live_session_routes.py](file:///D:/mha/mha/mental_health_backend/app/services/live_session_routes.py) -> `set_expert_status` & `create_consultation_request`
  - [app/services/professionals_routes.py](file:///D:/mha/mha/mental_health_backend/app/services/professionals_routes.py) -> `list_professionals`
- **Evidence**:
  ```python
  # register_routes.py
  "isApproved": False if role in ["psychiatrist", "doctor", "counselor", "mentor", "business_coach", "buddy"] else True

  # live_session_routes.py - set_expert_status
  if new_status == "online" and matching_docs:
      for doc in matching_docs:
          if doc.get("isApproved") is False:
              raise HTTPException(
                  status_code=403,
                  detail="Your professional profile is currently pending verification. You cannot go online until approved by the clinical admin team."
              )

  # live_session_routes.py - create_consultation_request
  if expert.get("isApproved") is False:
      raise HTTPException(
          status_code=403,
          detail="This professional profile is currently pending clinical verification."
      )

  # professionals_routes.py - Patient discovery
  filter_query = {"isApproved": {"$ne": False}}
  ```
- **Clinical Risk**: Unverified individuals could register on the platform and offer psychiatric or counseling services to vulnerable patients without credential verification.
- **Remediation**: Implemented strict three-layer gating: initial registration sets `isApproved: False`, going online is rejected with HTTP 403, consultation requests are blocked with HTTP 403, and unapproved providers are omitted from patient discovery lists.
- **Test Command**: `pytest tests/test_pilot_e2e_integration.py -k "test_scenario_02_provider_registration_gating"`
- **Actual Result**: **PASSED** (`isApproved: False` verified on registration; admin approval required).
- **Remaining Limitation**: Automated medical council registry verification (e.g. NMC/RCI API integration) is not yet available; verification relies on admin clinical document inspection.

---

### Finding 2.2: Crisis Risk Detection & Emergency Guidance Dispatch
- **Source File & Function**: [app/services/crisis_risk_engine_routes.py](file:///D:/mha/mha/mental_health_backend/app/services/crisis_risk_engine_routes.py) -> `evaluate_crisis_risk`
- **Evidence**:
  ```python
  CRISIS_KEYWORDS = [
      "suicide", "kill myself", "end my life", "want to die", "self harm",
      "cutting myself", "no reason to live", "hopeless", "domestic violence",
      "abuse", "severe panic", "cannot breathe", "hurting myself"
  ]
  HELPLINES = [
      {"name": "Tele-MANAS (Govt of India)", "number": "14416", "available": "24/7 Toll Free"},
      {"name": "KIRAN Mental Health Helpline", "number": "1800-599-0019", "available": "24/7"},
      {"name": "Vandrevala Foundation Helpline", "number": "+91 9999 666 555", "available": "24/7"},
      {"name": "NIMHANS Helpline", "number": "080-46110007", "available": "24/7"}
  ]
  ```
- **Clinical Risk**: Patients expressing active suicidal ideation or self-harm intent could be delayed or left without emergency intervention.
- **Remediation**: All user inputs in AI chat, clinical intake, and journals are evaluated against crisis triggers. High-risk scores (90.0) trigger immediate emergency helpline displays (Tele-MANAS 14416, KIRAN, Vandrevala) and log an immutable safety event in `risk_logs_collection`.
- **Test Command**: `pytest tests/test_pilot_e2e_integration.py -k "test_scenario_18_crisis_escalation_flow"`
- **Actual Result**: **PASSED** (`is_crisis: True`, `risk_level: HIGH`, Tele-MANAS helpline dispatched).
- **Remaining Limitation**: The platform is an outpatient teleconsultation ecosystem and does not provide physical emergency ambulance dispatch or inpatient triage.

---

### Finding 2.3: Clinical Safety Triage Center (Admin Dashboard)
- **Source File & Function**: 
  - [app/services/admin_control_routes.py](file:///D:/mha/mha/mental_health_backend/app/services/admin_control_routes.py) -> `list_safety_events` & `update_safety_event_status`
  - [mental_health_admin/src/pages/SafetyCenter.jsx](file:///D:/mha/mha/mental_health_admin/src/pages/SafetyCenter.jsx)
- **Evidence**:
  - Clinical leads and admins can inspect all safety alerts with filters for `risk_level` (HIGH, MEDIUM, LOW) and `status` (NEW, REVIEWING, RESOLVED, ESCALATED).
  - Every access to safety logs is audited in `audit_logs_collection` (`action: SAFETY_EVENT_ACCESSED`) with the administrator's ID and role for DISHA / HIPAA compliance.
  - Review notes and status transitions are recorded with before/after state diffs.
- **Test Command**: `pytest tests/test_pilot_e2e_integration.py -k "test_scenario_15_admin_safety_monitoring_audit"`
- **Actual Result**: **PASSED** (Events listed with pagination, audit log created).
- **Remaining Limitation**: Real-time push notifications to on-call clinical psychologists require SMS/webhook escalation setup.

---

## 3. CLINICAL SAFETY GAPS FOR WIDE PUBLIC LAUNCH

The following items are documented as prerequisites before open public launch (P1):
1. **Consent & Emergency Contact Form Validation**: Prior to starting a first consultation with a psychiatrist, patient must submit an active emergency contact phone number.
2. **Automated RCI/NMC Verification API**: Integration with government healthcare professional registries once public APIs are available.
3. **Clinical Prescription Disclaimers**: Explicit warning that Schedule X and narcotic substances cannot be prescribed via teleconsultation under Indian Telemedicine Guidelines.

---

## 4. CLINICAL SAFETY AUDIT CONCLUSION

With provider verification gating enforced and crisis detection active, NIVARA fulfills all clinical safety baseline requirements for a **Controlled Clinical Pilot**.
