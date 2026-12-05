# PHASE 11.2 — REAL-TIME INTEGRATION AUDIT

## 1. Socket.IO Architecture & Lifecycle
- **Server**: `app/services/chat_routes.py:37-53` mounted at `/socket.io` in `app/main.py:141` (using `AsyncRedisManager` when Redis is configured). Duplicate `@sio.event` handlers exist in unmounted `app/services/call_service_routes.py`.
- **Auth Security Gap (`chat_routes.py:585-587`)**: `connect` extracts `token`/`userId`/`role` and decrypts JWT if present, **but falls back to `return True` when `user_id` is missing**, allowing unauthenticated socket connections.
- **Client `SocketManager` (`lib/core/socket/socket_manager.dart`)**:
  - Reads `access_token` from `SecureStorage`, sends in `auth` & `query`, enables auto-reconnect, and rebinds `_listeners` & `_joinedRooms` on `onConnect`.
  - **Listener & Resource Leaks**: `disconnect()` (`L133-136`) does not call `socket?.dispose()` or clear `_listeners`/`_joinedRooms`. Consumers (`ChatDetailScreen`, `ChatController`, `ConsultationController`, `SessionController`, `ExpertDashboardController`, `ProviderEarningsScreen`) do not call `SocketManager().off(...)` on dispose.
  - **`WalletController` Timing Bug (`wallet_controller.dart:53-77`)**: Binds directly on `socketManager.socket` instead of `SocketManager().on(...)`; if initialized before `connect()`, wallet socket listeners are never registered.
  - **Parallel Socket Clients**: `ChatService` and `EnhancedChatService` create separate `io.Socket` instances; `socket_service.dart` is a stub.

## 2. Socket.IO Event & Flow Discrepancies
1. **`ObjectId` Crash on `SES-...` / `REQ-...` (`zego_socket.py` & `ping_engine.py`)**:
   - `live_session_routes.py` creates string IDs `REQ-XXXXXXXXXX` and `SES-XXXXXXXXXX`.
   - `zego_socket.py` (`L105,128,223,245,251,285,288`) and `ping_engine.py` (`L22,39,107`) unconditionally call `ObjectId(session_id)`, throwing `InvalidId`.
   - `ExpertDashboardController.acceptRequest()` (`L304`) emits `session.accept` with `REQ-...` after REST `/accept`, triggering this crash.
2. **Heartbeat Redis Key Mismatch**: `ping_engine.py:127,154` reads `heartbeat:{str(session["_id"])}` while `zego_socket.py:204` and `live_session_routes.py:544` write `heartbeat:{sessionId}` (`SES-...`).
3. **Unmatched Client Emits**: `ConsultationController` emits `consultation:end` (`L442`); `ExpertDashboardController` emits `consultation_reject` (`L328`) and `expert_status_update` (`L342,351`) — none have server `@sio.on` handlers.

## 3. ZegoCloud Audio/Video Call Audit
- **Backend Token Format (`app/utils/zego_utils.py:25-71`)**: `generate_zego_token` produces a custom HMAC-SHA256 base64 JSON payload rather than official Zego Token04 (`04...`) format; `live_session_routes.py` `/request` & `/accept` do not return Zego tokens at all.
- **Flutter Call UI**:
  - `ActiveConsultationScreen` (`L797-901`) renders **UI-only placeholders** for `ConsultationMode.voice` and `ConsultationMode.video` (never calls `ZegoCallService`).
  - `AudioCallScreen` & `VideoCallScreen` (which wrap `ZegoCallService`) are **unreachable**, their named routes `/audio-call` & `/video-call` are undefined in `AppRouter`, and they rely on `CallService` hitting nonexistent `/api/call/initiate` & `/api/call/end/:id`.
  - Android & iOS permissions in `AndroidManifest.xml` & `Info.plist` are declared, but runtime execution on physical devices is **NOT VERIFIED**.
