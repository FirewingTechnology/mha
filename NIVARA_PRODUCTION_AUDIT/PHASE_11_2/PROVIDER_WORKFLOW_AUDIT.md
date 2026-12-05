# PHASE 11.2 — PROVIDER WORKFLOW AUDIT

| Workflow | Classification | Evidence & Findings |
|---|---|---|
| Registration & Login | **PARTIAL** | `UniversalLoginScreen` logs in non-patient roles and routes to `ProviderShell`. `ProfessionalRegisterScreen` calls `POST /api/register` (`L129-135`), **but drops Step 2 fields** (`_specCtrl`, `_expCtrl`, `_bioCtrl`, `_licCtrl`) and **simulates Step 3 KYC** via local boolean toggles (`L45-48, 638-658`). |
| Professional Verification / Approval | **PASS (Backend) / PARTIAL (Flutter)** | Backend `check_professional_approval` (`approval_middleware.py`) enforces `isApproved is True` on status, prescriptions, availability, and ZegoMeet routes. Flutter registration does not upload KYC documents. |
| Profile Management | **PASS (Code)** | `ProfileScreen` & `ProfileEditScreen` call `GET/PUT /api/psychiatrists/:id` or `/counsellors/:id` (`profile_repository_impl.dart:32-62`). |
| Availability Management | **FAIL** | `ProviderShell` Tab 2 (`ProviderScheduleScreen`, `provider_shell.dart:155-166`) is a stub (`Center(child: Text('Schedule Screen for $role'))`). Backend `/api/doctor-availability/*` and `/api/counselor-availability/*` are not wired in Riverpod UI. |
| Appointment Requests & Live Queue | **PARTIAL** | `ExpertDashboardScreen` polls `GET /api/live_sessions/pending_for_expert` (2s) and listens via Socket.IO; scheduled `GET /api/appointments/requests` is not wired in `ProviderShell`. |
| Accept / Reject Consultation | **PARTIAL** | `ExpertDashboardController` calls `POST /api/live_sessions/accept` and `/reject`, then also emits `session.accept` with `REQ-...` causing `zego_socket.py` `ObjectId("REQ-...")` crash. |
| Schedule Management | **FAIL** | `ProviderScheduleScreen` is a text stub. |
| Patient Info Access & Auth | **FAIL (UI)** | `ProviderClientsScreen` (`ProviderShell` Tab 1) uses hardcoded mock clients (`Rahul Mehta`, `Priya Sharma`, `Vikram Joshi`, `L21-30`) with no-op buttons; `PatientHistoryScreen` is unreachable & hardcoded. |
| Audio / Video Consultation | **FAIL** | Provider flow opens `ChatDetailScreen` (`expert_dashboard_screen.dart:458`) on accept; Go-Live Audio/Video options (`L1077-1091`) only show toast messages; no provider Zego call launch exists. |
| Chat | **PARTIAL** | `ChatDetailScreen` works for messaging (`chat_message`), but leaks Socket.IO listeners on `dispose()`. |
| Session Completion | **PASS (Code)** | `POST /api/live_sessions/end` settles session & updates earnings. |
| Earnings | **PARTIAL** | `ProviderEarningsScreen` & `ExpertDashboardScreen` call `GET /api/expert/analytics/dashboard` + `GET /api/wallet/balance`, but `ExpertDashboardScreen` hardcodes `'142 Reviews'` (`L787`), `'120 Mins Live'` (`L802`), and `rating = 5.0`, and rate manager (`L1230`) is local-only. |
| Settlement History & Payout | **FAIL** | `ProviderEarningsScreen` `'Withdraw'` button (`L456-465`) shows a fake SnackBar and never calls `POST /api/settlements/request` or `GET /api/settlements/history`. |
| Notifications | **PARTIAL** | `NotificationRepositoryImpl` registers FCM token; no in-app notification center wired. |
| Prescriptions | **FAIL** | No reachable provider prescription UI; legacy `PrescriptionService` calls nonexistent `POST /api/prescriptions/create` & `GET /api/medicine` with mismatched snake_case schema. |
| Role-Based Access Separation | **PASS (Code)** | `SplashScreen` & `UniversalLoginScreen` route `user` to `PatientShell`, `admin` to `AdminShell`, and professional roles to `ProviderShell`; backend enforces `require_roles` + `check_professional_approval`. |
