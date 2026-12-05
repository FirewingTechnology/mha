# PHASE 11.4 — STAGING READINESS GATE

## Final Decision: **B. PARTIALLY VERIFIED — SPECIFIC FIXES REQUIRED**

*(Do not deploy yet. Wallet/Razorpay/Socket/P1 contract fixes are verified at code & mocked-test level, but independent verification uncovered specific Zego token delivery and `/my-session` gaps that must be fixed before controlled staging deployment.)*

## Specific Fixes Required Before Staging Deployment
1. **Include Zego Tokens in `/accept` & `/my-session` (`live_session_routes.py`)**:
   - Add `zegoCallerToken`, `zegoCalleeToken`, `zegoAppId`, and `zegoJoinUrl` to `acc_payload` (`L1453-1468`), the `/accept` REST response (`L1490-1498`), and `GET /api/live_sessions/my-session` (`L311-323`).
2. **Fix `GET /api/live_sessions/my-session` Status Filter & `sessionId` (`live_session_routes.py:300-310`)**:
   - Include `"CONNECTING"` and `"ACTIVE"` in the status query, and return `doc.get("sessionId") or str(doc["_id"])` instead of overwriting `sessionId` with `str(doc["_id"])`.
3. **Request Runtime Permissions in `ActiveConsultationScreen` (`active_consultation_screen.dart`)**:
   - Call `ZegoCallService.requestCallPermissions(isVideo: ...)` before rendering `ZegoCallService.buildCallWidget` in `_buildVoiceBody` / `_buildVideoBody`.
4. **Verify Zego Token Format (`zego_utils.py:48-58`)**:
   - Confirm whether ZegoCloud `ZegoUIKitPrebuiltCall(token: ...)` requires official Zego Token04 (`04...`) format vs custom HMAC JSON during staging/device testing.
5. **Restore Generated Artifact Before Commit**:
   - Restore `mental_health_flutter/android/build/reports/problems/problems-report.html` before committing `remediation/phase-11-3-p0-p1`.
