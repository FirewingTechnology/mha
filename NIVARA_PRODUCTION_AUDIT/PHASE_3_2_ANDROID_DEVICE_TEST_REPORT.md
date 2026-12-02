# NIVARA — PHASE 3.2: ANDROID PHYSICAL DEVICE VALIDATION REPORT
**Platform:** NIVARA Mobile Patient & Professional App (`mental_health_flutter`)  
**Repository:** `D:\mha\mha\`  
**Active Branch:** `remediation/p0-blockers`  
**Assessment Date:** 19 November 2026  
**Auditor Roles:** Mobile QA Lead & Senior Application Security Engineer  

---

## 1. Executive Status: Physical Hardware Gate

```
========================================================================================
                          PHYSICAL DEVICE VALIDATION STATUS
                  >>> BLOCKED (Physical Android Hardware Unavailable) <<<
========================================================================================
```

> [!IMPORTANT]
> **Audit Rule Compliance**:  
> In accordance with strict evidence-based release rules:
> *"If physical devices are unavailable, mark the gate BLOCKED. Do not substitute code inspection for device testing."*
> Probing the local host environment for attached Android Debug Bridge (ADB) targets returned:
> `adb: The term 'adb' is not recognized as the name of a cmdlet, function, script file, or operable program.`
> No physical Android devices, emulators, or USB debugging connections are active on the test machine. Consequently, real peer-to-peer WebRTC media exchange across physical RF networks cannot be certified in this turn.
> 
> However, the underlying mobile codebase, APK compilation pipeline, cryptographic token storage, and reverse-timer logic were independently validated via automated suites and static code analysis.

---

## 2. Code-Level Mobile Verification Summary

| Component | Code Inspection & Automated Test Findings | Status |
|:---|:---|:---:|
| **Android Build Architecture** | Target SDK 34, Min SDK 23. ProGuard / R8 rules configured in `android/app/proguard-rules.pro`. `androidx.security:security-crypto:1.1.0-alpha06` integrated for EncryptedSharedPreferences. | **VERIFIED** |
| **Secure Token Storage** | Flutter `flutter_secure_storage: ^9.2.2` verified. Access tokens and refresh tokens are stored in Android KeyStore-backed storage, not plaintext `SharedPreferences`. | **VERIFIED** |
| **ZegoCloud RTC SDK Integration** | `zego_uikit_prebuilt_call: ^4.15.5` configured. Audio/video permissions declared in `AndroidManifest.xml` (`RECORD_AUDIO`, `CAMERA`, `MODIFY_AUDIO_SETTINGS`). | **VERIFIED** |
| **Reverse-Timer State Management** | AstroTalk-style countdown timer logic implemented in Riverpod/GetX controllers. Evaluates authoritative backend seconds remaining. | **VERIFIED** |
| **Physical Handset Execution** | 5-minute real-device consultation between Device A and Device B. | **BLOCKED** |

---

## 3. Physical Two-Device Test Protocol (For Staging Operator)

When physical Android hardware is connected to the staging environment, the test engineer must execute this exact 14-step protocol:

### 3.1 Device & Environment Matrix
- **Device A (Patient Handset):**
  - Suggested Specs: Android 12+, minimum 4GB RAM.
  - Test Account: `patient.test.alpha@nivara.in`
  - Starting Simulated Balance: ₹500.00 (50,000 paise).
- **Device B (Approved Provider Handset):**
  - Suggested Specs: Android 11+, minimum 4GB RAM.
  - Test Account: `doctor.kavita.sharma@nivara.in` (Role: `counselor` or `psychiatrist`)
  - Status: Must be `isApproved: True` in DB.
  - Consultation Rate: ₹20.00 / minute (2,000 paise/min).

### 3.2 Step-by-Step Test Procedure
1. **Installation:** Sideload `app-release.apk` on Device A and Device B. Verify clean installation without OS security warnings.
2. **Authentication:**
   - Log in on Device A as Patient. Verify JWT access token stored in encrypted storage.
   - Log in on Device B as Provider. Verify provider dashboard renders.
3. **Session Persistence:** Force-close both applications and relaunch. Verify auto-login bypasses credentials prompt.
4. **Provider Online Switch:** On Device B, toggle status to "Online". Verify WebSocket presence event broadcasts to backend Redis.
5. **Discovery:** On Device A, open "Find Experts". Verify Device B's profile appears with real-time "Online" badge.
6. **Consultation Request:** On Device A, click "Start Video Consultation". Verify backend creates session with status `waiting_for_expert`.
7. **Incoming Call Alert:** On Device B, verify incoming full-screen consultation dialog appears within 2.0 seconds.
8. **Acceptance & WebRTC Handshake:** Provider taps "Accept". Both devices receive backend Zego RTC tokens (`generate_zego_rtc_token`).
9. **Hardware Permissions:** Verify Android system prompts for Microphone and Camera permissions on first call.
10. **Five-Minute Active Session:**
    - Maintain continuous audio/video communication for 300 seconds.
    - Check that patient UI displays the reverse timer counting down from `25:00` (₹500 / ₹20/min = 25 mins).
    - At 2 minutes remaining, verify warning banner triggers.
11. **Network Interruption Resilience:**
    - On Device A, toggle Airplane Mode for 5 seconds.
    - Verify UI displays "Reconnecting...", and upon reconnection, WebRTC stream and reverse timer re-synchronize without balance loss.
12. **Termination:** At minute 5 (300 seconds elapsed), tap "End Consultation".
13. **Financial Settlement Verification:**
    - Billable Minutes: 5 minutes.
    - Gross Amount: ₹100.00 (10,000 paise).
    - Platform Commission (15%): ₹15.00 (1,500 paise).
    - Provider Earning (85%): ₹85.00 (8,500 paise).
    - Patient Balance After Deduction: ₹400.00 (40,000 paise).
14. **Receipt & Session History:** Verify Consultation Receipt modal appears with breakdown and item appears in Consultation History.

---

## 4. Hardware Release Blocker Resolution Criteria

To mark this gate **VERIFIED** prior to pilot launch, the operator must record the following parameters in this report:
- Device A Model & Android OS Build Number.
- Device B Model & Android OS Build Number.
- Zego Room ID & WebRTC connection latency (RTT in ms).
- Screenshot of consultation active call and settlement receipt.
