# NIVARA — PHASE DB-7.1: SECURITY & CLINICAL DATA AUDIT
## Healthcare Data Governance, Clinical Safety Controls & Privacy Implementation Evidence

**Repository:** `D:\mha\mha\`  
**Branch:** `remediation/p0-blockers`  
**Audit Date:** 2026-11-23  
**Auditor Roles:** Healthcare Security Architect, Clinical Safety QA Lead, Privacy Auditor

---

### 1. Scope & Legal Disclaimer

> [!IMPORTANT]
> **COMPLIANCE NOTICE**: This report provides **technical implementation evidence** of security controls, data partitioning, and clinical safeguards found in the source code.  
> It **DOES NOT constitute a formal legal certification** of compliance with the Digital Personal Data Protection Act (DPDP), HIPAA, or NMC Telemedicine Practice Guidelines. Formal legal clearance requires external legal counsel attestation.

---

### 2. Forensic Review of Clinical Security Controls

#### 2.1 Clinical Quarantine Enforcement
- **Requirement**: Unverified practitioners must never appear in public search, accept bookings, or initiate teleconsultations.
- **Implementation Evidence**:
  - `Professional` model (`app/db/postgres/models/professionals.py`):
    ```python
    is_approved: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False, index=True)
    approval_status: Mapped[str] = mapped_column(String(32), default="PENDING_VERIFICATION", nullable=False)
    ```
  - `approval_middleware.py`: Rejects consultation initiation if `is_approved is False`.
  - Administrative approval (`/admin/approve_doctor`) is strictly protected by JWT role requirement `require_roles(["admin"])`.
- **Verdict**: **VERIFIED IN CODE**.

#### 2.2 Patient Health Information (PHI) & Data Separation
- **Architecture**:
  - **Structured Metadata in PostgreSQL**: User UUID, custom ID, phone, email, appointment times, fee in paise, payment order IDs.
  - **Sensitive Clinical Data in MongoDB**: Intake questionnaires, real-time WebRTC chat history, clinical assessment forms.
  - **JWE Encryption**: Sensitive user profile fields utilize JWE (`JSON Web Encryption`) with AES-256-GCM authenticated encryption.
- **Verdict**: **VERIFIED IN CODE**.

#### 2.3 Audit Logging & Non-Repudiation
- **Implementation**:
  - `audit_logs_collection` in MongoDB records critical clinical actions:
    - `SESSION_ENDED`, `PRESCRIPTION_ISSUED`, `DOCTOR_APPROVED`, `REFUND_TRIGGERED`.
  - Every log entry captures `actorId`, `actorRole`, `timestamp` (UTC), `action`, and payload metadata.
- **Verdict**: **VERIFIED IN CODE**.

#### 2.4 Secrets Handling & Environment Isolation
- Inspection of `app/db/postgres/session.py` and `app/core/config.py`:
  - Zero hardcoded passwords or database URLs in source code.
  - All credentials read from environment variables (`DATABASE_URL`, `POSTGRES_PASSWORD`, `MONGO_URI`, `JWE_SECRET_KEY`, `RAZORPAY_WEBHOOK_SECRET`).
  - `.gitignore` properly excludes `.env`, `*.pem`, `*.key`.
- **Verdict**: **VERIFIED IN CODE**.

---

### 3. Unresolved Governance & Operational Compliance Requirements

The following requirements remain outstanding prior to a formal public launch:
1. **Formal Consent Logging**: While consent checkboxes exist in Flutter frontend, the backend lacks an explicit `patient_consents` table recording timestamp, IP address, and consent policy version for DPDP Act audit trails.
2. **Data Retention & Erasure Automation**: DPDP Act mandates right to erasure / right to be forgotten. While `SoftDeleteMixin` exists in PostgreSQL (`deleted_at`), automated cascading erasure across MongoDB chat logs is not yet implemented.
3. **Backup & Restore Drill**: Regular automated snapshots on Render / AWS have not been subjected to a formal restore drill.
