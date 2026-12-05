# PHASE 11.2 — API CONTRACT VALIDATION

## 1. Critical Contract & Schema Mismatches

| Area | Flutter Code (`mental_health_flutter/`) | Backend Contract (`mental_health_backend/`) | Impact |
|---|---|---|---|
| **Wallet Razorpay Verify** | `PaymentsRepositoryImpl.verifyCallback` (`L23-29`) & `WalletRepositoryImpl.verifyTopUp` (`L71-87`) omit `idempotency_key` | `RazorpayWalletCallbackRequest` (`razorpay_schemas.py:53-60`) **requires** `idempotency_key: str` | **422 Unprocessable Entity** on every Razorpay wallet top-up verification |
| **Patient Registration** | `AuthRepositoryImpl.register` (`L42-43`) sends `'dob'` and `'city'` | `register_routes.py:47` expects `'dateOfBirth'` and has no `'city'` param | `dob` & `city` silently dropped; server 18+ age validation bypassed |
| **Professional Registration** | `ProfessionalRegisterScreen._submitRegistration` (`L129-135`) omits `specialization`, `experienceYears`, `licenseNumber`, `shortBio`, `profilePhoto` | `register_routes.py:49-57` accepts all 5 professional fields | Provider profile registered without credentials/bio |
| **Live Session Cancel** | `ConsultationRepository.cancelRequest` (`L60-61`) calls `POST /api/live_sessions/cancel` | Route does **not** exist in `live_session_routes.py` | **404 Not Found** when patient cancels waiting request |
| **Audio / Video Call Service** | `CallService` calls `POST /api/call/initiate`, `PUT /api/call/end/:id`, `GET /api/call/history` | None exist (only `GET /api/calls/list` exists) | **404 Not Found** on `AudioCallScreen` / `VideoCallScreen` |
| **Legacy Payment Service** | `PaymentService` (`L46-201`) omits `appointment_id`/`idempotency_key`, posts JSON to query-param admin-only `/wallet/recharge_wallet`, calls nonexistent `/wallet/withdraw` | `RazorpayOrderCreate` / `RazorpayCallbackRequest` / `wallet_routes.py` | Broken if invoked |
| **Appointments** | `AppointmentService` sends snake_case (`patient_id`, `doctor_id`, `scheduled_at`) to `POST /api/appointments` (admin/psychiatrist-only) & `PUT /api/appointments/:id` | `AppointmentCreation` expects camelCase (`patientId`, `doctorId`, `startTime`, `endTime`, `date`, `reasonForVisit`); patient booking is `POST /api/appointments/request` | **422 / 403 / 404** |
| **Professionals Double Prefix** | `AppointmentService` (`L461-544`) passes `/api/professionals/...` to `ApiService` (`baseUrl` already ends with `/api`) | `/api/professionals/...` | Calls `/api/api/professionals/...` (**404**) |
| **ProfessionalDashboardService** | Uses `AppConfig.baseUrl` (no `/api`) & mostly omits `Authorization` header | Routes are under `/api/...` and require Bearer JWT | **404 / 401** |
| **Prescriptions & Medicines** | `PrescriptionService` calls `POST /api/prescriptions/create`, `GET /api/prescriptions/:id`, `/download`, `GET /api/medicine`, `/medicine/search?q=` with snake_case | `POST /api/prescriptions` (camelCase `patientId`, `prescribedBy`, `medicineName`), `GET /api/medicines/search?name=` | **404 / 422** |
| **Assessments** | `AssessmentService` uses singular `/assessment/*` (`/submit`, `/results`, `/progress`, `/draft`) | `assesment_routes.py` uses plural `/api/assessments`, `/api/assessments-questions`, `POST /api/user-assessments` | **404** |

## 2. Base URL & Environment Configuration
- `AppConfig.baseUrl` (`lib/config/app_config.dart:5`): `String.fromEnvironment('API_BASE_URL', defaultValue: 'https://mental-health-backend-5mt2.onrender.com')`
  - Note: Default points to legacy Render URL (`onrender.com`), **not** staging (`https://nivara-api.187.126.121.78.nip.io`) unless overridden at build time via `--dart-define=API_BASE_URL=...`.
- Token refresh endpoint: `AppConfig.refreshTokenEndpoint = '/token/refresh'` (`app_config.dart:49`) matches backend `POST /api/token/refresh`.
- `apiClientProvider` (`lib/services/api_service.dart:310`) returns `ApiService` instead of `ApiClient`, splitting Riverpod repositories across two separate Dio instances.
