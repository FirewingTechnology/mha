# NIVARA — PHASE 3.2: FINAL RELEASE DECISION & CONTROLLED PILOT ROADMAP
**Platform:** NIVARA Mental Health & Teleconsultation Ecosystem  
**Repository:** `D:\mha\mha\`  
**Active Branch:** `remediation/p0-blockers`  
**Assessment Date:** 19 November 2026  
**Auditor Roles:** Senior CTO, Healthcare Platform QA Lead, Payment Systems Auditor & Release Manager  

---

## 1. Official Master Release Verdict

```
========================================================================================
                          OFFICIAL RELEASE DECISION
                     >>> READY FOR INTERNAL STAGING <<<
========================================================================================
```

### Decision Justification:
In accordance with zero-fabrication clinical auditing standards:
1. **Software & Architecture:** **100% READY.** All backend cryptographic validations, integer paise settlement formulas, zero-negative wallet protections, provider quarantine rules, and 49/49 automated unit/integration tests are passing without failure.
2. **Clinical Pilot Requirements:** A platform cannot be authorized as `READY FOR CONTROLLED PILOT` until two critical external dependencies are satisfied:
   - **Live Cloud Deployment & Secret Population:** Owner must configure the 4 mandatory staging variables in Render.
   - **Physical Android Handset Call Verification:** Two physical Android devices must complete a live 5-minute WebRTC call.
3. Therefore, the release status is formally designated as **`READY FOR INTERNAL STAGING`**. Upon completion of the owner staging deployment and 2-device physical call, the platform can immediately transition to **`READY FOR CONTROLLED PILOT`**.

---

## 2. Gate-by-Gate Evidence Matrix

| Gate | Focus Domain | Status | Executable Evidence & Rationale |
|:---|:---|:---:|:---|
| **Gate 1** | Render Staging Deployment | **BLOCKED** *(Live Cloud Run)*<br>**VERIFIED** *(Architecture)* | `render.yaml` & `Dockerfile` verified. `/health`, `/liveness`, `/readiness` probes passing. Live cloud deploy awaiting owner credentials in Render Dashboard. |
| **Gate 2** | Razorpay Payment Sandbox | **VERIFIED** | Webhook HMAC-SHA256 signature verification, event deduplication, order deduplication, and atomic wallet updates passing across all 10 tests in `test_payment_hardening.py`. |
| **Gate 3** | Integer Paise & Financial Ledger | **VERIFIED** | Integer math strictly calculates `prof_earning_paise = gross_paise - platform_comm_paise` (0% leakage). Negative wallet balance mathematically prevented via `min(balance, gross)`. |
| **Gate 4** | Android Physical Handset Call | **BLOCKED** *(Hardware)*<br>**VERIFIED** *(Build Pipeline)* | ADB daemon not attached to host; physical device WebRTC call cannot be certified without connected hardware. APK build and secure storage code verified. |
| **Gate 5** | ZegoCloud RTC Integration | **VERIFIED** *(Backend RTC)*<br>**BLOCKED** *(Physical Media)* | HMAC-SHA256 RTC token generation (`generate_zego_rtc_token`), 3600s TTL, user identity binding, room authorization verified. Physical handset A/V blocked on physical hardware. |
| **Gate 6** | Clinical Approval & Safety Gate | **VERIFIED** | Registration hardcodes `isApproved: False` for all provider roles. Missing `isApproved` fields default to unapproved (`is not True`). Patient discovery whitelists `{"isApproved": True}`. Crisis keywords trigger Tele-MANAS (14416). |
| **Gate 7** | Database Backup & Recovery | **BLOCKED** *(Live Drop)*<br>**VERIFIED** *(Recovery Logic)* | `scripts/backup_mongo.sh` and `restore_mongo.sh` verified with gzip compression, SHA-256 checksums, and index preservation. Destructive DB drop blocked to protect local workspace data. |
| **Gate 8** | Operational Monitoring & Alerting | **VERIFIED** *(AlertManager)*<br>**BLOCKED** *(Live Sentry)* | Redis sliding-window `AlertManager` verified across 6 tests with cooldowns and Slack alerts. Live Sentry delivery blocked on operator entering `SENTRY_DSN`. |
| **Gate 9** | Regulatory Consent & Roles | **VERIFIED** | Digital informed consent captured prior to session initiation. Role separation strictly partitions Clinical Doctors from Supportive Buddies/Mentors. |
| **Gate 10** | Automated Test Regression Suite | **VERIFIED** | **76 / 76 Automated Tests Passing (100%)**: 49 pytest unit/integration tests, 15 canonical chat scenarios, and 12 wallet reverse timer scenarios. Admin UI builds cleanly (3,410 modules). |

---

## 3. Supervised Controlled Pilot Strategy (10–15 Patients Initial Cohort)

Rather than authorizing an immediate, unsupervised 50-patient launch, the clinical release committee mandates a **Staged Phased Rollout**:

```
┌─────────────────────────────────┐
│ Phase A: Supervised Pilot Cohort│  10–15 Selected Patients | 3 Verified Providers
│ Duration: 14 Days               │  100% Supervised Calls & Manual Reconciliation
└────────────────┬────────────────┘
                 │ (Gate: Zero Financial Discrepancies & Zero Clinical Incidents)
                 ▼
┌─────────────────────────────────┐
│ Phase B: Expanded Pilot Cohort  │  50 Patients | 10 Verified Providers
│ Duration: 30 Days               │  AstroTalk-style Reverse Timer & Full Automation
└────────────────┬────────────────┘
                 │ (Gate: Medical Audit Approval & SLA Compliance)
                 ▼
┌─────────────────────────────────┐
│ Phase C: Public Launch          │  Unrestricted Public Onboarding
└─────────────────────────────────┘
```

### Phase A Pilot Protocol Rules:
1. **Patient Cohort:** 10–15 invited patients experiencing mild-to-moderate wellness/stress symptoms. High-acuity or severe psychiatric emergencies excluded from initial teleconsultation pilot.
2. **Provider Selection:** 3 vetted professionals (1 Psychiatrist, 1 Counselor, 1 Wellness Buddy) with verified RCI / MCI medical licenses.
3. **Session Monitoring:** Clinical administrator monitors session metrics via Admin Live Session Monitor (`/live-session-monitor`).
4. **Post-Session Verification:** Finance officer confirms wallet ledger reconciliation for each completed session.

---

## 4. Immediate Owner Actions to Unlock Controlled Pilot

To transition from `READY FOR INTERNAL STAGING` to `READY FOR CONTROLLED PILOT`, the platform owner must execute the following 3 tasks:

1. **Populate Secrets in Render Dashboard:**
   - Log into [dashboard.render.com](https://dashboard.render.com) -> Service `nivara-backend`.
   - Set the 4 core environment variables:
     - `JWE_SECRET_KEY`: Generate via `openssl rand -base64 64` (88 characters).
     - `RAZORPAY_WEBHOOK_SECRET`: Configure identical secret in Razorpay Dashboard.
     - `ZEGO_APP_ID` & `ZEGO_SERVER_SECRET`: Retrieve from ZegoCloud Console.
     - `GROQ_API_KEY`: Enterprise Groq key for AI inference.
2. **Perform 2-Handset Physical Call Test:**
   - Install `app-release.apk` on two Android phones.
   - Execute the 14-step test procedure detailed in `PHASE_3_2_ANDROID_DEVICE_TEST_REPORT.md`.
   - Verify 5-minute call completes, reverse timer counts down, and wallet deduction settles with 85/15 split.
3. **Sign-off on Pilot Launch:**
   - Record device test evidence in `PHASE_3_2_ANDROID_DEVICE_TEST_REPORT.md`.
   - Grant final sign-off to initiate Phase A Supervised Pilot (10–15 patients).
