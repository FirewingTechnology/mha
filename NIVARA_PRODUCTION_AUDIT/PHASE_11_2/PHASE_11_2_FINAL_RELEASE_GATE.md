# PHASE 11.2 — FINAL RELEASE GATE

## 1. Quantitative Metrics & Readiness Percentages

| Metric | Count / Value | Denominator / Basis |
|---|---|---|
| **1. Total Flutter screens discovered** | **70** | `27` in `lib/core/` & `lib/features/` + `43` in `lib/screens/` |
| **2. Total backend endpoints discovered** | **263** | `262` OpenAPI REST ops (`205 AUTH`, `57 PUBLIC`) + `1` `/socket.io` mount |
| **3. Total endpoints integrated (Flutter)** | **30** | Distinct valid backend REST endpoints called by active reachable Riverpod flows (`30 / 262` = **11.5%** of all backend ops; `30 / ~197` non-admin ops = **15.2%**) |
| **4. Total endpoints tested** | **138 passed, 4 skipped** (backend); **20 passed** (Flutter unit/widget) | Mocked/unit coverage only; **0** live Flutter↔Backend E2E tests |
| **5. Total missing integrations** | **13** major modules/APIs | Appointments, Prescriptions, Assessments, Settlements, Reviews, Availability, AI backend modules, etc. |
| **6. Total broken integrations** | **9** | Wallet `verify-callback` (422), Chat Quick Top-Up, `/live_sessions/cancel` (404), Voice/Video Zego calls, `/video-call` & `/audio-call` routes, `zego_socket.py` `ObjectId("REQ-...")` crash, `ProgressChartScreen`, `AppointmentService` double `/api/api/`, `ProfessionalDashboardService` missing `/api` |
| **7. Total mock/static implementations** | **21 reachable** (+ **10+ unreachable**) | Screens in `HomeScreen` carousels, `CommunityScreen`, `AssessmentsScreen`, `ProviderClientsScreen`, `ProviderScheduleScreen` stub, `ExpertDashboardScreen` stats |
| **8. Patient application readiness** | **PARTIAL / FAIL on critical flows** | `16` of `34` patient workflows PASS or PARTIAL; `18` FAIL (`47.1%` partial+pass, `17.6%` clean code-pass: `6/34`) |
| **9. Provider application readiness** | **PARTIAL / FAIL on critical flows** | `2` of `16` workflows PASS (`Profile`, `Session Completion` + RBAC); `7` PARTIAL; `7` FAIL |
| **10. Backend API readiness** | **PASS (Unit/Mocked) / PARTIAL (Integration)** | `138` pytest passed; 2 P1/P0 bugs found (`zego_socket.py` `ObjectId("REQ-...")` + `live_session_routes.finalize_consultation_session` hold double-debit risk) |
| **11. Financial workflow readiness** | **FAIL (Flutter↔Backend E2E)** | Backend P0 unit tests PASS, but Flutter `verify-callback` 422s (`idempotency_key`), Quick Top-Up skips Razorpay, and Provider Withdraw is fake |
| **12. Real-time workflow readiness** | **FAIL (Voice/Video) / PARTIAL (Chat)** | Chat messaging works with listener leaks; Voice/Video calls are UI-only placeholders + `ObjectId` & Redis key mismatch on server |
| **13. Overall Flutter ↔ Backend Readiness** | **33.3%** (`4 / 12` core modules functional or partial; `19 / 70` = `27.1%` reachable API-wired screens) | Defined on `12` core Flutter↔Backend modules & `70` discovered screens |

## 2. Final Decision
**C. NOT READY — CRITICAL BLOCKERS** *(for Flutter Mobile App Production/Pilot Release)*

*(Note: Backend core REST APIs, `mental_health_admin/`, and `nivara_web/` remain ready for controlled staging as verified in Phase 11.1, while `mental_health_flutter/` requires the P0/P1 integration fixes below before mobile pilot/release.)*

## 3. Prioritized Findings (P0 / P1 / P2 / P3)

### P0 — Critical Blockers
1. **Razorpay Wallet Verification Fails (`422`)**: `PaymentsRepositoryImpl.verifyCallback` (`L23-29`) & `WalletRepositoryImpl.verifyTopUp` (`L71-87`) omit required `idempotency_key` (`razorpay_schemas.py:53-60`).
2. **Voice/Video Consultations Are UI-Only + Undefined Routes**: `ActiveConsultationScreen` (`L797-901`) renders placeholder icons instead of `ZegoCallService`; `ProblemTypeFilterScreen` (`L280-302`) pushes undefined `/video-call` & `/audio-call`.
3. **`zego_socket.py` & `ping_engine.py` `ObjectId` Crash + Redis Key Mismatch**: Unconditional `ObjectId(session_id)` crashes on `REQ-...`/`SES-...` IDs (`zego_socket.py:105+`, `ping_engine.py:22+`); heartbeat keys diverge (`_id` vs `sessionId`).
4. **Potential Double-Debit on `/live_sessions/start` Holds**: `live_session_routes.py:188` debits wallet via `create_wallet_hold`, and `finalize_consultation_session` (`L827-835, 867-871`) debits again directly via `update_wallet_balance` without reconciling the hold.

### P1 — High Priority
5. **Professional Registration Drops Credentials & Simulates KYC**: `ProfessionalRegisterScreen` (`L45-48, 129-144`) discards `specialization`, `experienceYears`, `licenseNumber`, `shortBio` and fakes document uploads.
6. **Patient Registration `dob`/`city` Mismatch**: `AuthRepositoryImpl.register` (`L42-43`) sends `dob`/`city`; backend expects `dateOfBirth` (`register_routes.py:47`).
7. **Quick Top-Up in Chat Skips Razorpay Checkout**: `ChatDetailScreen._openQuickTopUpModal` (`L586-592`) never launches Razorpay or calls `verify-callback`.
8. **Provider Withdraw Button Is Fake**: `ProviderEarningsScreen` (`L456-465`) shows a local SnackBar instead of calling `POST /api/settlements/request`.
9. **Missing `POST /api/live_sessions/cancel`**: `ConsultationRepository.cancelRequest` (`L60-61`) hits nonexistent route (`404`).
10. **Socket.IO `connect` Allows Unauthenticated Connections**: `chat_routes.py:585-587` returns `True` when `user_id` is missing.
11. **Hardcoded Admin Bypass in Binary**: `lib/services/auth_service.dart:41-58` (`admin@mentalhealth.app` / `Admin@123456`).
12. **Appointments, Schedule, Prescriptions & Assessments Unwired/Broken**: `ProviderScheduleScreen` is a stub; `ProviderClientsScreen`, `AssessmentsScreen`, `AIJournalScreen`, `AIExpertMatcherScreen` use static/mock data; `ProgressChartScreen` crashes on unmounted `AuthProvider`.

### P2 — Medium Priority
13. `PaymentsController.initiateTopup` (`L70`) uses `(amount * 100).toInt()` instead of `orderData['amount']`.
14. `SocketManager` listener leaks (`off()` never called on dispose) & `WalletController._initSocketListeners` timing bug (`L53-77`).
15. `apiClientProvider` (`api_service.dart:310`) returns `ApiService` instead of `ApiClient`; duplicate `ChatService`/`EnhancedChatService` sockets.
16. `ChatDetailScreen:194` ignores `remSec == 0` on countdown tick; `UniversalLoginScreen` "Forgot password?" (`L460-467`) is a fake SnackBar.
17. `wallet_hold_routes.py:12` mounted at `/wallet/holds` without `/api` prefix; `AppConfig.baseUrl` defaults to `onrender.com`.

### P3 — Low Priority / Cleanup
18. Remove or archive 31 unreachable legacy screens and fix 3 FastAPI duplicate `operation_id`s (`assesment_routes.py`, `room_routes.py`, `reset_password_user.py`).
19. Resolve 2 `unused_import` warnings in `lib/config/app_config.dart`.
