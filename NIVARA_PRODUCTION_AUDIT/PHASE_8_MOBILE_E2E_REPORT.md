# PHASE 8 — MOBILE E2E REPORT (`mental_health_flutter`)

**Target:** `mental_health_flutter/` (`66` screen/page files)  
**Date:** 2026-12-02  

---

## 1. Physical Device Availability Check

- **Command:** `adb devices`
- **Observed Result:** `adb` not installed on PATH; **0 physical Android or iOS devices connected**.
- **Test Status:** **NOT EXECUTED** (physical device tests were not simulated or marked as passed).

## 2. Two-Device Staging E2E Test Plan (Ready for Execution)

Execute with **Device A (Patient)** and **Device B (Psychiatrist/Counselor)** pointing at staging `nivara-backend`:
1. Patient registration (18+ age validation) & login; verify JWE/JWT token storage.
2. Provider login & admin approval check (`isApproved=true`).
3. Expert discovery (`GET /api/doctors`, `GET /api/counselors`).
4. Appointment booking (`POST /api/appointments`) + concurrent slot conflict check (`409`).
5. Consultation acceptance, ZegoCloud audio/video join, Socket.IO chat & reconnect recovery.
6. Razorpay sandbox wallet top-up, reverse timer billing, 85/15 settlement verification.
7. Consultation history, receipt verification, token refresh, and logout.
*(Anonymize all test user IDs/screenshots before archiving results.)*
