# PHASE 11.2 — PATIENT WORKFLOW AUDIT

| # | Workflow | Classification | Evidence & Findings |
|---|---|---|---|
| 1 | Registration | **PARTIAL** | `PatientRegisterScreen` calls `POST /api/register` via `AuthController`, but sends `dob` & `city`; backend expects `dateOfBirth` and ignores `city` (`register_routes.py:47`). |
| 2 | Login | **PASS (Code)** | `UniversalLoginScreen` -> `AuthController.login` -> `POST /api/login` + `GET /api/user/profile` + `WalletController.fetchAll()`. |
| 3 | OTP Verification | **PASS (Code)** | `UniversalLoginScreen` wires `POST /api/otp/send-mobile` and `POST /api/otp/verify-mobile` via `AuthRepositoryImpl`. |
| 4 | Token Refresh | **PASS (Code)** | `ApiClient` & `ApiService` both point to `AppConfig.refreshTokenEndpoint` (`/token/refresh`) and invoke `onSessionExpired` on failure. |
| 5 | Logout | **PASS (Code)** | `ProfileScreen` -> `AuthController.logout()` -> `POST /api/logout` + `SecureStorage.clearAll()`. |
| 6 | Profile Management | **PASS (Code)** | `ProfileScreen` & `ProfileEditScreen` integrate `GET/PUT /api/patients/:id`. |
| 7 | Professional Discovery | **PASS (Code)** | `DiscoverScreen` & `HomeScreen` call `GET /api/professionals/discover`. |
| 8 | Professional Detail | **PARTIAL** | Expert details shown in bottom sheets on `DiscoverScreen`; no dedicated full-page detail screen wired. |
| 9 | Search & Filters | **PARTIAL** | `DiscoverScreen` filters experts, but header search icon (`L142`) is a no-op; `ProblemTypeFilterScreen` loads `/doctors` & `/counselors` but crashes on Call tap. |
| 10 | Appointment Booking | **FAIL** | No reachable Riverpod booking flow. Legacy `AppointmentService.createAppointment` hits `POST /api/appointments` (admin/psychiatrist-only, snake_case mismatch) instead of `POST /api/appointments/request`. |
| 11 | Appointment History | **FAIL** | No reachable patient appointment history screen (`history_screen.dart` is unreachable & hardcoded `[]`). |
| 12 | Appointment Cancellation | **FAIL** | Legacy `AppointmentService.cancelAppointment` calls nonexistent `PUT /api/appointments/:id`. |
| 13 | Rescheduling | **FAIL** | No Flutter UI or working repository call for `PUT /api/appointments/:id/reschedule`. |
| 14 | Consultation Initiation | **PARTIAL** | `POST /api/live_sessions/request` + `ConsultationWaitingDialog` works, but `cancelRequest` calls nonexistent `POST /api/live_sessions/cancel`. |
| 15 | Audio Consultation | **FAIL** | `ActiveConsultationScreen` voice mode is a UI-only placeholder; `AudioCallScreen` is unreachable, `/audio-call` route is undefined, and `CallService` calls nonexistent `/api/call/initiate`. |
| 16 | Video Consultation | **FAIL** | `ActiveConsultationScreen` video mode is a UI-only placeholder; `VideoCallScreen` is unreachable, `/video-call` route is undefined, and `CallService` calls nonexistent `/api/call/initiate`. |
| 17 | ZegoCloud Token Generation | **FAIL** | `live_session_routes.py` `/request` & `/accept` do not return Zego tokens; `zego_socket.py` crashes with `ObjectId("REQ-...")`; `ZegoCallService` has no working token flow. |
| 18 | Chat & Real-Time Messaging | **PARTIAL** | `ChatDetailScreen` integrates `GET /api/chat/history` and Socket.IO `chat_message`/`typing_*`, but leaks socket listeners on `dispose()`. |
| 19 | Wallet Balance | **PASS (Code)** | `WalletScreen` & `HomeScreen` call `GET /api/wallet/balance` and `GET /api/wallet/transaction_history`. |
| 20 | Wallet Top-Up | **PARTIAL** | `WalletScreen` opens Razorpay SDK via `PaymentsController`, but `ChatDetailScreen` quick top-up skips Razorpay checkout completely. |
| 21 | Razorpay Verification | **FAIL** | `PaymentsRepositoryImpl.verifyCallback` & `WalletRepositoryImpl.verifyTopUp` omit required `idempotency_key`, causing `422 Unprocessable Entity` on `POST /api/payments/wallet/verify-callback`. |
| 22 | Session Billing & Countdown | **PARTIAL** | Backend `calculate_session_tick` works, but `ChatDetailScreen:194` (`if (remSec > 0)`) ignores `0`, and `live_session_routes.finalize_consultation_session` risks double-debiting `/start` holds. |
| 23 | Consultation Completion | **PASS (Code)** | `POST /api/live_sessions/end` updates session & emits `consultation_ended`. |
| 24 | Consultation History | **FAIL** | No reachable consultation history screen wired to backend. |
| 25 | Reviews & Ratings | **FAIL** | `ReviewService` (`GET /api/reviews/list`, `POST /api/reviews`) is not wired to any reachable screen. |
| 26 | Notifications | **PARTIAL** | `NotificationRepositoryImpl` registers/unregisters FCM tokens, but `DiscoverScreen` bell icon is a no-op and `ProfileScreen` notification tile is a no-op. |
| 27 | AI Companion | **PARTIAL** | `AICompanionScreen` calls OpenAI/ElevenLabs directly from client (requiring client `--dart-define` keys), bypassing backend AI endpoints. |
| 28 | PHQ-9 / GAD-7 Assessment | **FAIL (Backend)** | `AssessmentsScreen` runs 100% local quizzes & hardcoded history; `AssessmentService` uses wrong `/assessment/*` paths and is only on unreachable `AssessmentScreen`. |
| 29 | Wellness Zone | **FAIL (Backend)** | `WellnessScreen` is unreachable UI-only; `ProgressChartScreen` crashes on unmounted `AuthProvider`; `WellnessFeedScreen` is hardcoded. |
| 30 | Journal & Gratitude | **FAIL (Backend)** | `AIJournalScreen` is 100% local in-memory state; ignores `/api/journal/*`. |
| 31 | Breathing & Meditation | **PARTIAL (UI)** | `SelfHealingScreen` & `SelfHealingHubScreen` are static/SnackBar lists; `EmotionMusicPlayerScreen` has no audio player. |
| 32 | Account Settings | **FAIL** | `SettingsScreen` is unreachable UI-only; `ProfileScreen` settings rows are no-ops; "Forgot password?" on login is a fake SnackBar. |
| 33 | Privacy & Consent | **FAIL** | No reachable consent/privacy management flow wired to backend (`FamilyModeScreen` is static). |
| 34 | Help & Support | **FAIL** | `ProfileScreen` "Help & Support" row is a no-op; `EmergencySupportScreen` is unreachable with US numbers and no-op SOS. |
