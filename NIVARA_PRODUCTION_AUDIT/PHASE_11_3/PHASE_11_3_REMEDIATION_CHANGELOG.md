# PHASE 11.3 — REMEDIATION CHANGELOG

- **Branch**: `remediation/phase-11-3-p0-p1` (branched from `staging/phase-11-verified` at `bd19005`)
- **Production Authority**: `MONGODB_PRIMARY` (unchanged)

## Changed Files
### Backend (`mental_health_backend/`)
1. `app/services/wallet_service.py` — Marked upfront holds created by `create_wallet_hold` with `"debitedUpfront": True`.
2. `app/services/live_session_routes.py` — Reconciled upfront holds via `commit_wallet_hold` / `release_wallet_hold` in `finalize_consultation_session` (preventing double-debit); added Zego token generation on `/accept` for call modes; added `POST /api/live_sessions/cancel`.
3. `app/services/zego_socket.py` — Replaced unconditional `ObjectId(session_id)` with `ObjectId.is_valid` + `sessionId`/`requestId` fallback across `session.accept`, `session.end`, `session.reject`, and `session.expired`.
4. `app/services/ping_engine.py` — Replaced unconditional `ObjectId(session_id)` in `terminate_session` and standardized `check_sessions()` to read `heartbeat:{sessionId}` with `_id` fallback.
5. `app/services/chat_routes.py` — Rejected unauthenticated Socket.IO `connect` attempts (`return False` when `user_id` is missing).
6. `tests/test_phase11_3_p0_p1_remediation.py` — Added 5 mocked regression tests covering hold settlement, concurrent/duplicate finalization, `/cancel`, `SES-...`/`REQ-...` socket/ping handling, and unauthenticated Socket.IO rejection.

### Flutter (`mental_health_flutter/`)
7. `lib/features/payments/data/repositories/payments_repository_impl.dart` — Guaranteed `idempotency_key` in `verifyCallback`.
8. `lib/features/payments/presentation/controllers/payments_controller.dart` — Used server `orderData['amount']` (paise) and sent `idempotency_key` in `_handlePaymentSuccess`.
9. `lib/features/wallet/data/repositories/wallet_repository_impl.dart` — Added `idempotency_key` to `verifyTopUp`.
10. `lib/features/chat/presentation/pages/chat_detail_screen.dart` — Wired quick top-up to `paymentsControllerProvider.notifier.initiateTopup(amt)` and fixed `if (remSec >= 0)` countdown tick handling.
11. `lib/features/wallet/presentation/controllers/wallet_controller.dart` — Migrated wallet listeners to `SocketManager().on(..., autoConnect: false)`.
12. `lib/core/socket/socket_manager.dart` — Added `socket?.dispose()` in `disconnect()` and optional `autoConnect` parameter on `on()`.
13. `lib/core/router/app_router.dart` — Added `/video-call` and `/audio-call` route handlers.
14. `lib/features/session/data/models/consultation_models.dart` — Added `zegoToken` field parsed from `zegoCallerToken`/`zegoToken`/`token`.
15. `lib/features/session/presentation/pages/active_consultation_screen.dart` — Replaced static Voice/Video placeholders with `ZegoCallService.buildCallWidget`.
16. `lib/features/auth/data/repositories/auth_repository_impl.dart` & `lib/features/auth/presentation/controllers/auth_controller.dart` — Fixed `'dob'` -> `'dateOfBirth'` and added `specialization`, `experienceYears`, `licenseNumber`, `shortBio`.
17. `lib/screens/auth/professional_register_screen.dart` — Passed Step 2 professional fields on registration submit.
18. `lib/services/auth_service.dart` — Removed hardcoded `admin@mentalhealth.app` / `Admin@123456` admin bypass.
19. `lib/services/appointment_service.dart` — Removed duplicate `/api` prefix on `/professionals/*` calls.
20. `test/phase11_3_contracts_test.dart` — Added contract & routing unit tests for `zegoCallerToken` parsing and `/video-call` & `/audio-call` routes.
