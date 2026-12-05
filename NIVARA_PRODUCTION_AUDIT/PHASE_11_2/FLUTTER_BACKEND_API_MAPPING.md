# PHASE 11.2 — FLUTTER ↔ BACKEND API MAPPING

## 1. Active Riverpod Screen-to-API Matrix

| Screen | Action | Method & Endpoint | Repository / Controller | Auth & States | Status & Gaps |
|---|---|---|---|---|---|
| `SplashScreen` | App boot / restore | `GET /api/user/profile` | `LaunchController` -> `AuthController` -> `AuthRepositoryImpl` | Bearer JWT; Loading + Retry | **PARTIAL**: version & preload are `Future.delayed` stubs |
| `UniversalLoginScreen` | Password / OTP / Google login | `POST /api/login`, `/otp/send-mobile`, `/otp/verify-mobile`, `/google` | `AuthController` -> `AuthRepositoryImpl` | Public -> JWT saved in `SecureStorage`; Loading + Error SnackBar | **PARTIAL**: "Forgot password?" is fake SnackBar |
| `PatientRegisterScreen` | Register patient | `POST /api/register` | `AuthController` -> `AuthRepositoryImpl` | Multipart FormData; Loading + Error SnackBar | **PARTIAL**: sends `dob` & `city`, backend expects `dateOfBirth` (no `city`) |
| `ProfessionalRegisterScreen` | Register provider | `POST /api/register` | `AuthController` -> `AuthRepositoryImpl` | Multipart FormData; Loading + Error SnackBar | **PARTIAL**: drops Step 2 (`spec`, `exp`, `bio`, `license`); Step 3 KYC simulated |
| `DiscoverScreen` | Load live experts | `GET /api/professionals/discover` | `DiscoverController` -> `DiscoverRepositoryImpl` | Bearer JWT; Loading + Empty (errors swallowed) | **INTEGRATED**: header search & bell are no-ops |
| `DiscoverScreen` / `HomeScreen` | Request live session | `POST /api/live_sessions/request`, `GET /api/live_sessions/request_status/:id` | `ConsultationController` -> `ConsultationRepository` | Bearer JWT; Waiting dialog + countdown | **PARTIAL**: `cancelRequest` hits nonexistent `/api/live_sessions/cancel` |
| `ActiveConsultationScreen` | Chat / Voice / Video session | `POST /api/live_sessions/connected`, `/ping`, `/end`, `GET /chat/history` + Socket.IO | `ConsultationController`, `ChatController` | Bearer JWT; Loading + Warning banners | **PARTIAL**: Chat works; Voice/Video modes are **UI-only placeholders** |
| `ChatDetailScreen` | Live chat & quick top-up | `GET /api/chat/history`, `POST /api/live_sessions/end`, `POST /api/payments/wallet/create-order` | `ChatController`, `ConsultationController`, `WalletController` | Bearer JWT; Loading + Offline banner | **PARTIAL**: Quick top-up skips Razorpay checkout & `verify-callback` |
| `WalletScreen` | View balance & history | `GET /api/wallet/balance`, `GET /api/wallet/transaction_history` | `WalletController` -> `WalletRepositoryImpl` | Bearer JWT; Loading + Error Retry + Empty | **INTEGRATED** |
| `WalletScreen` | Razorpay top-up | `POST /api/payments/wallet/create-order`, `POST /api/payments/wallet/verify-callback` | `PaymentsController` -> `PaymentsRepositoryImpl` | Bearer JWT; Loading + Error SnackBar | **BROKEN CONTRACT**: `verify-callback` omits required `idempotency_key` (422) |
| `ProfileScreen` / `ProfileEditScreen` | View & update profile, logout | `GET/PUT /api/{patients,psychiatrists,counsellors}/:id`, `POST /api/logout` | `ProfileController`, `AuthController` | Bearer JWT; Loading + Save SnackBar | **PARTIAL**: Settings rows on `ProfileScreen` are no-ops |
| `ExpertDashboardScreen` | Poll requests, accept/reject, online toggle | `GET /api/live_sessions/pending_for_expert`, `GET /api/expert/analytics/dashboard`, `POST /api/live_sessions/{accept,reject,set_status}` | `ExpertDashboardController` | Bearer JWT; Refresh only | **PARTIAL**: Rate manager is local-only; `142 Reviews`/`120 Mins Live` hardcoded |
| `ProviderEarningsScreen` | Earnings dashboard & payout | `GET /api/expert/analytics/dashboard` | Direct `ApiClient().dio` + Socket.IO | Bearer JWT; Loading + Error Retry + Empty | **PARTIAL**: Withdraw button is a fake SnackBar (never calls `/api/settlements/request`) |
| `ProblemTypeFilterScreen` | Filter experts & start call | `GET /api/doctors`, `GET /api/counselors` | Legacy `AppointmentService` | Bearer JWT; Loading + Error SnackBar | **BROKEN**: Call buttons push undefined `/video-call` & `/audio-call` routes |
| `ProgressChartScreen` | Wellness chart | `GET /api/wellness/summary` | Direct `http.get` + unmounted `AuthProvider` | Throws `ProviderNotFoundException` | **BROKEN**: Exception swallowed, renders `0` / `N/A` |

## 2. Major Architectural & Transport Findings
1. **Duplicate Dio Clients & Misnamed Provider**: `apiClientProvider` (`lib/services/api_service.dart:310`) actually returns `ApiService` (not `ApiClient`), splitting repositories across two separate Dio/token-refresh implementations.
2. **Double `/api/api/` Prefix**: `AppointmentService` (`lines 461,492,525,544`) passes `/api/professionals/...` to `ApiService` whose `baseUrl` already ends with `/api`.
3. **Missing `/api` Prefix**: `ProfessionalDashboardService` (`lines 14-190`) uses `AppConfig.baseUrl` without `/api` and lacks `Authorization` headers on most calls.
