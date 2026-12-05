# PHASE 11.4 — ZEGOCLOUD END-TO-END AUDIT

## 1. Audited Files
- Backend: `app/utils/zego_utils.py`, `app/services/zego_socket.py`, `app/services/ping_engine.py`, `app/services/chat_routes.py`, `app/services/live_session_routes.py`
- Flutter: `consultation_models.dart`, `active_consultation_screen.dart`, `zego_call_service.dart`, `app_router.dart`

## 2. Verification Findings
- **ObjectId & Custom Session IDs**: **VERIFIED**. `zego_socket.py` and `ping_engine.py` check `ObjectId.is_valid(session_id)` and fall back to `sessionId`/`requestId` queries.
- **Redis Heartbeat Key Consistency**: **VERIFIED**. `ping_engine.py` reads `heartbeat:{sessionId}` with `heartbeat:{_id}` fallback, matching `zego_socket.py:204` and `live_session_routes.py`.
- **Authenticated Socket.IO Connections**: **VERIFIED**. `chat_routes.py:585-587` returns `False` when `user_id` is missing.
- **Actual Call Widget Integration**: **VERIFIED (UI)** in `ActiveConsultationScreen._buildVoiceBody` & `_buildVideoBody` (`ZegoCallService.buildCallWidget`), and `/video-call` & `/audio-call` routes in `app_router.dart`.

## 3. Critical Gaps Found During Independent Verification
1. **Zego Token Omitted From Delivery Payloads (Blocker for Token-Auth Calls)**:
   - `live_session_routes.py:1398-1422` writes `zegoCallerToken` & `zegoCalleeToken` to Mongo `session_doc`, **but `acc_payload` (`L1453-1468`), REST `/accept` (`L1490-1498`), and `GET /my-session` (`L311-323`) do NOT include `zegoCallerToken` or `zegoCalleeToken`**, so `ConsultationSessionModel.zegoToken` on Flutter will be `null`!
2. **`GET /api/live_sessions/my-session` Status & ID Mismatch (`L300-310`)**:
   - Queries `"status": {"$in": ["initiated", "active", "reconnecting"]}` (misses `"CONNECTING"` and `"ACTIVE"` created by `/accept` and `/connected`), and overwrites `sessionId` with `str(doc["_id"])` instead of `doc.get("sessionId")`.
3. **Runtime Permissions Not Requested in `ActiveConsultationScreen`**:
   - `ZegoCallService.requestCallPermissions` is not called before rendering `ZegoCallService.buildCallWidget` inside `ActiveConsultationScreen`.
4. **Custom HMAC Token vs Official Zego Token04**:
   - `zego_utils.py:48-58` emits a custom base64 JSON+HMAC string instead of ZegoCloud's official Token04 (`04...`) binary format.
5. **Physical Device Media Test**: **NOT EXECUTED** (no physical Android/iOS device attached).
