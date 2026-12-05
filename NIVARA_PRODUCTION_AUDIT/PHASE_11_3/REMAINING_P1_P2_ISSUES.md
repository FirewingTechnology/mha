# PHASE 11.3 — REMAINING P1 & P2 ISSUES

These items were outside the targeted P0/P1 remediation scope or require dedicated product/UI implementation before full production release:

## Remaining P1 Feature / Screen Gaps
1. **Provider Payout & KYC Upload**: `ProviderEarningsScreen` `'Withdraw'` button still shows a SnackBar instead of calling `POST /api/settlements/request`; `ProfessionalRegisterScreen` Step 3 KYC document upload remains simulated booleans.
2. **Provider Schedule & Clients**: `ProviderShell` Tab 2 (`ProviderScheduleScreen`) is a placeholder; `ProviderClientsScreen` uses hardcoded mock clients.
3. **Scheduled Appointments, Prescriptions & Assessments**: No reachable Riverpod UI for `POST /api/appointments/request`, `POST /api/prescriptions`, or `POST /api/user-assessments`; `AssessmentsScreen`, `AIJournalScreen`, `AIExpertMatcherScreen`, and `CommunityScreen` remain local/mocked.
4. **Broken Legacy `ProgressChartScreen`**: Calls unmounted `Provider.of<AuthProvider>`.

## Remaining P2 Cleanup / Hygiene
5. Unify `apiClientProvider` (`lib/services/api_service.dart:310`) to return `ApiClient`, and remove duplicate `ChatService`/`EnhancedChatService` sockets + `SocketManager.off()` cleanup on widget dispose.
6. Wire `UniversalLoginScreen` "Forgot password?" to `AuthRepositoryImpl.forgotPassword` and `ProfileScreen` Settings/Help/Notifications tiles.
7. Standardize `wallet_hold_routes.py` prefix (`/wallet/holds` vs `/api/wallet/holds`) and validate `zego_utils.py` Token04 compatibility on physical devices.
8. Archive/remove 31 unreachable legacy screens and 3 duplicate FastAPI `operation_id`s.
