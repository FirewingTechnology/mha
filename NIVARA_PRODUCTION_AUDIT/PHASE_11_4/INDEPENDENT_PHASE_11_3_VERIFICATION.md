# PHASE 11.4 — INDEPENDENT PHASE 11.3 VERIFICATION

**Branch**: `remediation/phase-11-3-p0-p1` (based on `staging/phase-11-verified` at `bd19005`)
**Database Authority**: `MONGODB_PRIMARY` (unchanged)

## Verification Matrix of Phase 11.3 Claims

| Phase 11.3 Claim | Independent Verdict | Evidence & Exact Gaps |
|---|---|---|
| Wallet upfront hold double-debit fixed | **VERIFIED (Code + Mocked Test)** | `wallet_service.py:374` persists `"debitedUpfront": True`; `live_session_routes.py:827-858` branches on `debitedUpfront is True` to call `commit_wallet_hold` / `release_wallet_hold` instead of debiting twice. |
| Razorpay `idempotency_key` & paise fixed | **VERIFIED (Code + Mocked Backend)** | `payments_repository_impl.dart:24-28`, `payments_controller.dart:70,97`, `wallet_repository_impl.dart:85`, and `chat_detail_screen.dart:588` all match `RazorpayWalletCallbackRequest` (`razorpay_schemas.py:53-60`) and `payment_hardened_routes.py:456-525`. |
| Non-ObjectId session IDs & Redis keys fixed | **VERIFIED (Code + Mocked Test)** | `zego_socket.py:105-290` & `ping_engine.py:22-156` guard `ObjectId.is_valid(session_id)` and check `heartbeat:{sessionId}` with `_id` fallback. |
| Socket.IO rejects unauthenticated connections | **VERIFIED (Code + Mocked Test)** | `chat_routes.py:585-587` returns `False` when `user_id` is missing. |
| ZegoCloud end-to-end token delivery & call flow | **PARTIALLY VERIFIED — GAPS FOUND** | `live_session_routes.py:1401-1422` generates `zegoCallerToken`/`zegoCalleeToken`, **but omits them from `acc_payload` (`L1453-1468`), REST `/accept` (`L1490-1498`), and `/my-session` (`L296-323`)**. `/my-session` also misses uppercase `CONNECTING`/`ACTIVE` statuses. `ActiveConsultationScreen` does not invoke `ZegoCallService.requestCallPermissions`, and `zego_utils.py:48-58` uses custom HMAC JSON instead of Zego Token04 (`04...`). |
| `/video-call` & `/audio-call` routes | **VERIFIED (Unit Route Test)** | `app_router.dart:49-71` resolves both routes to `VideoCallScreen` & `AudioCallScreen`. (Note underlying `CallService` still hits nonexistent `/call/*` backend endpoints.) |
| Flutter P1 contract fixes | **VERIFIED (Code)** | `POST /api/live_sessions/cancel` (`live_session_routes.py:1284`), `dateOfBirth` + provider fields (`auth_repository_impl.dart:33-51`), removal of hardcoded admin bypass (`auth_service.dart:39-41`), and removal of `/api/api/` prefix (`appointment_service.dart:462-545`) verified. |
