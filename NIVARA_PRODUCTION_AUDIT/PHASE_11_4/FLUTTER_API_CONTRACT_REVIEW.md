# PHASE 11.4 — FLUTTER API CONTRACT REVIEW

| Contract Area | Verified Status | Evidence |
|---|---|---|
| **Razorpay `verify-callback`** | **VERIFIED** | `payments_repository_impl.dart`, `payments_controller.dart`, `wallet_repository_impl.dart` supply `idempotency_key` matching `RazorpayWalletCallbackRequest`. |
| **Patient Registration (`dob` → `dateOfBirth`)** | **VERIFIED** | `auth_repository_impl.dart:42` sends `dateOfBirth` matching `register_routes.py:47`. (`city` param omitted since backend does not accept it.) |
| **Professional Registration Fields** | **VERIFIED** | `professional_register_screen.dart:135-138` passes `specialization`, `experienceYears`, `licenseNumber`, `shortBio` through `AuthController` & `AuthRepositoryImpl`. (Step 3 KYC remains simulated.) |
| **Cancellation API (`/live_sessions/cancel`)** | **VERIFIED** | `live_session_routes.py:1284-1320` matches `ConsultationRepository.cancelRequest()`. |
| **Hardcoded Admin Bypass** | **VERIFIED REMOVED** | `auth_service.dart:39-41` no longer contains `admin@mentalhealth.app` / `Admin@123456`. |
| **Professionals Prefix (`/professionals/*`)** | **VERIFIED** | `appointment_service.dart:462-545` no longer prepends duplicate `/api/`. |
| **Token Refresh & Role Separation** | **VERIFIED** | `AppConfig.refreshTokenEndpoint = '/token/refresh'`; `SplashScreen` & `UniversalLoginScreen` separate `user`, `admin`, and professional shells. |
| **Remaining Unwired Legacy Calls** | **KNOWN GAPS** | `CallService` (`/call/initiate`, `/call/end/:id`), `AppointmentService` (`/appointments/:id`), `PrescriptionService` (`/prescriptions/create`), `AssessmentService` (`/assessment/*`), and `ProviderEarningsScreen` Withdraw button remain unaligned/unwired. |
