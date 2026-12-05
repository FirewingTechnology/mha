# PHASE 11.2 — MISSING API AND FEATURE GAPS

## 1. Master API Completeness Matrix

| Module | Flutter Screens | Required APIs | Available Backend APIs | Integrated APIs (Reachable) | Tested APIs (Mocked/Unit) | Missing / Broken APIs | Status |
|---|---|---|---|---|---|---|---|
| Auth & Onboarding | 15 (6 reachable) | 9 | 19 | 8 | 5 | `forgot-password` unused; `dob`/`city` mismatch; pro fields dropped | **PARTIAL** |
| Patient Profile | 2 | 2 | 6 | 2 | 0 | Settings/Help/Notifications tiles are no-ops | **PARTIAL** |
| Expert Discovery & Filters | 3 (2 reachable) | 3 | 15 | 3 | 0 | Double `/api/api/` in `AppointmentService`; filter screen crashes on Call | **PARTIAL** |
| Appointments & Schedule | 3 (1 stub) | 7 | 11 | 0 | 7 | Patient booking, history, cancel, reschedule, provider schedule missing in UI | **FAIL** |
| Live Consultations (Chat) | 2 (1 reachable) | 8 | 17 + WS | 7 | 3 | `/live_sessions/cancel` missing; `consultation:end` unmatched | **PARTIAL** |
| Audio / Video Calls (Zego) | 3 (2 unreachable) | 4 | 2 + WS | 0 | 1 | Voice/Video UI-only in `ActiveConsultationScreen`; `/call/*` missing; `ObjectId` crash | **FAIL** |
| Wallet & Razorpay | 1 (+ Chat modal) | 4 | 16 | 4 | 9 | `verify-callback` omits `idempotency_key` (422); Quick Top-Up skips checkout | **FAIL** |
| Provider Earnings & Payouts | 2 | 3 | 5 | 2 | 3 | Withdraw button is fake SnackBar (`/settlements/*` unused) | **FAIL** |
| Prescriptions & Medicines | 0 reachable | 5 | 6 | 0 | 3 | No reachable UI; `PrescriptionService` has wrong paths & schemas | **FAIL** |
| Assessments (PHQ-9/GAD-7) | 2 (1 unreachable) | 4 | 8 | 0 | 2 | `AssessmentsScreen` is local-only; `AssessmentService` uses `/assessment/*` | **FAIL** |
| AI Companion & AI Wellness | 12 | 12 | ~35 | 0 backend (2 external) | 0 | `AIJournal`, `AIExpertMatcher`, `DigitalTwin`, `RecoveryCoach`, etc. are mock/static | **FAIL** |
| Community, Rewards & Referrals | 5 (3 unreachable) | 4 | 0 | 0 | 0 | Hardcoded UI; no backend Community/Rewards/Referrals APIs | **FAIL** |

## 2. Categorized Gap Lists

- **A. Backend APIs Not Used by Flutter (232 of 262)**:
  - Admin/Founder/CEO/RBAC/Warehouse/Enterprise APIs (~65 ops — served by `mental_health_admin/` & `mental_health_founder_app/`).
  - Unused Patient/Provider APIs (~167 ops): `/api/appointments/*`, `/api/appointments/requests`, `/api/settlements/*`, `/api/prescriptions/*`, `/api/medicines/*`, `/api/assessments/*`, `/api/user-assessments`, `/api/reviews/*`, `/api/doctor-availability/*`, `/api/counselor-availability/*`, `/api/journal/*`, `/api/expert-match/*`, `/api/wellness/*`, `/api/digital-twin/*`, `/api/recovery/*`, `/api/self-healing/*`, `/api/family/*`, `/api/emotion/*`, `/api/crisis/*`, `/wallet/holds/*`.
- **B. Flutter Features With No Backend API**:
  - `CommunityScreen` & `AnonymousHealingCommunityScreen`, `ReferralsScreen`, `RewardsScreen`, `GamesScreen`, `HealingSpaceScreen` (audio/particles), `EmergencySupportScreen` SOS action.
- **C. APIs Called by Flutter But Missing From Backend**:
  - `POST /api/live_sessions/cancel` (`ConsultationRepository:60`)
  - `POST /api/call/initiate`, `PUT /api/call/end/:id`, `GET /api/call/history` (`CallService`)
  - `POST /api/wallet/withdraw` (`PaymentService:196`)
  - `PUT /api/appointments/:id` (`AppointmentService:103,122,140`)
  - `POST /api/prescriptions/create`, `GET /api/prescriptions/:id`, `GET /api/prescriptions/:id/download`, `GET /api/medicine` (`PrescriptionService`)
  - `/api/assessment/*` singular routes (`AssessmentService`)
- **D. Incorrectly Integrated APIs**:
  - `POST /api/payments/wallet/verify-callback` (omits `idempotency_key` -> 422)
  - `POST /api/register` (patient sends `dob`/`city`; provider omits `specialization`, `experienceYears`, `licenseNumber`, `shortBio`)
  - `AppointmentService` (`/api/api/professionals/*` double prefix; snake_case to `POST /api/appointments`)
  - `ProfessionalDashboardService` (uses `baseUrl` without `/api` and no auth header)
  - `ProgressChartScreen` (`Provider.of<AuthProvider>` crashes)
- **E. Mock / Static Data Still Present**:
  - 21 reachable UI/mock screens (`CommunityScreen`, `AssessmentsScreen`, `AIJournalScreen`, `AIExpertMatcherScreen`, `AnonymousHealingCommunityScreen`, `DigitalTwinVisualizerScreen`, `EmotionMusicPlayerScreen`, `FamilyModeScreen`, `HeatmapAnalyticsScreen`, `RecoveryCoachScreen`, `RecoveryJourneyScreen`, `SelfHealingHubScreen`, `SelfHealingScreen`, `TherapistWorkspaceScreen`, `WellnessFeedScreen`, `ProviderClientsScreen`, etc.) + `ExpertDashboardScreen` hardcoded `'142 Reviews'` & `'120 Mins Live'`.
- **F. Broken Workflows**:
  - Wallet Razorpay top-up verification (`422` missing `idempotency_key`), Quick Top-Up in chat (skips checkout), Voice/Video calls (UI placeholders + undefined `/video-call` & `/audio-call` routes + `ObjectId("REQ-...")` socket crash), Provider withdrawal (fake SnackBar), `ProgressChartScreen` (`ProviderNotFoundException`).
- **G. Duplicate or Obsolete Code**:
  - Duplicate HTTP clients (`ApiClient` vs `ApiService` misnamed as `apiClientProvider` vs `http` vs raw `Dio()`).
  - Duplicate Socket clients (`SocketManager`, `ChatService`, `EnhancedChatService`, `SocketService` stub).
  - 31 unreachable screens in `lib/features/` and `lib/screens/`.
  - 3 FastAPI duplicate `operation_id`s (`save_user_assessment`, `create_room`, `change_password`).
