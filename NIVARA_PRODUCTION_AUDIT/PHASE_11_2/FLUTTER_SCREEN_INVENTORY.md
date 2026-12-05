# PHASE 11.2 — FLUTTER SCREEN INVENTORY

**Total Screen / Page / Shell Files Discovered**: **70** (`27` in `lib/core/` & `lib/features/`, `43` in legacy `lib/screens/`)
**Named Routes in `AppRouter` (`lib/core/router/app_router.dart`)**: **10** (`/`, `/login`, `/register`, `/register_professional`, `/workspace`, `/onboarding`, `/welcome`, `/shell`, `/home`, `/admin`)

## 1. Classification Summary
- **Fully implemented / API integrated**: 8 (`PatientShell`, `AICompanionScreen` [external OpenAI/ElevenLabs], `ChatDetailScreen`, `DiscoverScreen`, `ProfileEditScreen`, `WalletScreen`, `PatientRegisterScreen`, `UniversalLoginScreen` [wrapper/page])
- **Partially integrated**: 8 (`SplashScreen`, `ExpertDashboardScreen`, `HomeScreen`, `ProfileScreen`, `ActiveConsultationScreen`, `ProfessionalRegisterScreen`, `ProviderEarningsScreen`, `ProviderShell`)
- **UI only / Mock-static data (reachable)**: 17 (`AdminShell`, `OnboardingScreen`, `WelcomeScreen`, `WorkspaceSelectorScreen`, `CommunityScreen`, `AIExpertMatcherScreen`, `AIJournalScreen`, `AnonymousHealingCommunityScreen`, `AssessmentsScreen`, `DigitalTwinVisualizerScreen`, `EmotionMusicPlayerScreen`, `FamilyModeScreen`, `HealingSpaceScreen`, `HeatmapAnalyticsScreen`, `RecoveryCoachScreen`, `RecoveryJourneyScreen`, `SelfHealingHubScreen`, `SelfHealingScreen`, `TherapistWorkspaceScreen`, `WellnessFeedScreen`, `ProviderClientsScreen` — 21 total reachable UI/mock screens)
- **Broken (reachable)**: 2 (`ProblemTypeFilterScreen` pushes undefined `/video-call` & `/audio-call`; `ProgressChartScreen` calls `Provider.of<AuthProvider>` which is not mounted in `main.dart`)
- **Unreachable screens**: 31 (including `ChatRoomsScreen`, `MoodTrackingScreen`, `CategoriesScreen` [pushes undefined `/discover`], `EmergencySupportScreen`, `BecomeExpertScreen`, `ReferralsScreen`, `RewardsScreen`, `ActiveSessionScreen`, `SettingsScreen`, `WellnessScreen`, `AssessmentScreen`, `AudioCallScreen`, `VideoCallScreen`, `WellnessTrackingScreen`, `PatientHistoryScreen`, `GamesScreen`, `HistoryScreen`, `ChatRequestsScreen`, `EnhancedChatDetailScreen`, and legacy `lib/screens/auth/*` redirects/broken duplicates)

## 2. Core & Feature Screens (`lib/core/` & `lib/features/` — 27 files)

| # | File | Route / Access | Role | Classification | Error / Loading / Empty States |
|---|---|---|---|---|---|
| 1 | `lib/core/router/patient_shell.dart` | `/shell` | Patient | Fully implemented (6-tab shell) | N/A |
| 2 | `lib/features/admin/presentation/pages/admin_shell.dart` | `/admin` | Admin | UI only (`launchUrl` to `ADMIN_WEB_URL`) | SnackBar on failure |
| 3 | `lib/features/ai_companion/presentation/pages/ai_companion_screen.dart` | `PatientShell` tab 2 | Patient | API integrated (direct OpenAI/ElevenLabs, not backend `/api/*`) | Loading + Error banner |
| 4 | `lib/features/auth/presentation/pages/onboarding_screen.dart` | `/onboarding` | Shared | UI only (3 static slides) | N/A |
| 5 | `lib/features/auth/presentation/pages/splash_screen.dart` | `/` | Shared | Partially integrated (version & preload `Future.delayed` stubs) | Loading + Retry |
| 6 | `lib/features/auth/presentation/pages/universal_login_screen.dart` | `/login` | Shared | Partially integrated ("Forgot password?" is fake SnackBar) | Loading + Error SnackBar |
| 7 | `lib/features/auth/presentation/pages/welcome_screen.dart` | `/welcome` | Shared | UI only | N/A |
| 8 | `lib/features/auth/presentation/pages/workspace_selector_screen.dart` | `/workspace` | Shared | UI only (selected workspace ID not persisted) | N/A |
| 9 | `lib/features/chat/presentation/pages/chat_detail_screen.dart` | Imperative | Shared | API integrated (Quick Top-Up skips Razorpay checkout) | Loading + Offline banner |
| 10 | `lib/features/chat/presentation/pages/chat_rooms_screen.dart` | **Unreachable** | Shared | Unreachable / API integrated | Loading + Empty; no Error UI |
| 11 | `lib/features/community/presentation/pages/community_screen.dart` | `PatientShell` tab 3 | Patient | Mock-static data (hardcoded groups/webinar/posts; FAB no-op) | None |
| 12 | `lib/features/daily_mood/presentation/pages/mood_tracking_screen.dart` | **Unreachable** | Patient | Unreachable / UI only | None |
| 13 | `lib/features/discover/presentation/pages/categories_screen.dart` | **Unreachable** | Patient | Unreachable / Broken (pushes undefined `/discover`) | None |
| 14 | `lib/features/discover/presentation/pages/discover_screen.dart` | `PatientShell` tab 1 | Patient | API integrated (header search & bell no-ops) | Loading + Empty; no Error UI |
| 15 | `lib/features/emergency/presentation/pages/emergency_support_screen.dart` | **Unreachable** | Patient | Unreachable / UI only (US 988/741741; SOS no-op) | None |
| 16 | `lib/features/expert_dashboard/presentation/pages/expert_dashboard_screen.dart` | `ProviderShell` tab 0 | Provider | Partially integrated (`142 Reviews`/`120 Mins Live` hardcoded; rate sheet local-only) | Refresh only; no Error banner |
| 17 | `lib/features/home/presentation/pages/home_screen.dart` | `/home` & Tab 0 | Patient | Partially integrated (live wallet/experts + static carousels) | Loading + Empty |
| 18 | `lib/features/profile/presentation/pages/become_expert_screen.dart` | **Unreachable** | Shared | Unreachable / UI only | None |
| 19 | `lib/features/profile/presentation/pages/profile_edit_screen.dart` | Imperative | Shared | API integrated | Loading + Error SnackBar |
| 20 | `lib/features/profile/presentation/pages/profile_screen.dart` | Tab 5 / Tab 4 | Shared | Partially integrated (Settings tiles `onTap: () {}` no-ops) | Loading; no Error UI |
| 21 | `lib/features/referrals/presentation/pages/referrals_screen.dart` | **Unreachable** | Patient | Unreachable / Mock-static data | None |
| 22 | `lib/features/rewards/presentation/pages/rewards_screen.dart` | **Unreachable** | Patient | Unreachable / Mock-static data | None |
| 23 | `lib/features/session/presentation/pages/active_consultation_screen.dart` | Imperative | Patient | Partially integrated (Chat works; Voice/Video UI-only placeholders) | Loading + Banners + Ended |
| 24 | `lib/features/session/presentation/pages/active_session_screen.dart` | **Unreachable** | Patient | Unreachable / Partially integrated (legacy v1) | Waiting + Empty + Ended |
| 25 | `lib/features/settings/presentation/pages/settings_screen.dart` | **Unreachable** | Shared | Unreachable / UI only (all action tiles no-ops) | None |
| 26 | `lib/features/wallet/presentation/pages/wallet_screen.dart` | `PatientShell` tab 4 | Patient | API integrated (note `idempotency_key` omitted on verify) | Loading + Error Retry + Empty |
| 27 | `lib/features/wellness/presentation/pages/wellness_screen.dart` | **Unreachable** | Patient | Unreachable / UI only | None |

## 3. Legacy Screens (`lib/screens/` — 43 files)
- **Reachable & API integrated**: `patient_register_screen.dart` (wrapper/page), `universal_login_screen.dart` (wrapper).
- **Reachable & Partially integrated / Incomplete**: `professional_register_screen.dart` (drops Step 2 fields; Step 3 KYC simulated), `provider_shell.dart` (Tab 2 `ProviderScheduleScreen` is a text placeholder), `provider_earnings_screen.dart` (Withdraw button is a fake SnackBar).
- **Reachable & Broken**: `problem_type_filter_screen.dart` (pushes undefined `/video-call` & `/audio-call`), `progress_chart_screen.dart` (`Provider.of<AuthProvider>` throws `ProviderNotFoundException`).
- **Reachable & Mock-static / UI-only (14 screens from HomeScreen carousels)**: `ai_expert_matcher_screen.dart`, `ai_journal_screen.dart`, `anonymous_healing_community_screen.dart`, `assessments_screen.dart`, `digital_twin_visualizer_screen.dart`, `emotion_music_player_screen.dart`, `family_mode_screen.dart`, `healing_space_screen.dart`, `heatmap_analytics_screen.dart`, `recovery_coach_screen.dart`, `recovery_journey_screen.dart`, `self_healing_hub_screen.dart`, `self_healing_screen.dart`, `therapist_workspace_screen.dart`, `wellness_feed_screen.dart`, plus `provider_clients_screen.dart` (`ProviderShell` Tab 1).
- **Unreachable (20 legacy screens)**: `screens/admin/admin_shell.dart`, `login_screen.dart`, `portal_selection_screen.dart`, `provider_login_screen.dart`, `provider_register_screen.dart`, `register_screen.dart`, `screens/auth/splash_screen.dart` (broken `AuthProvider`), `screens/auth/welcome_screen.dart`, `screens/auth/workspace_selector_screen.dart` (broken `AuthProvider`), `chat_requests_screen.dart`, `enhanced_chat_detail_screen.dart`, `patient_history_screen.dart`, `assessment_screen.dart`, `audio_call_screen.dart`, `video_call_screen.dart`, `screens/patient/chat_detail_screen.dart`, `games_screen.dart`, `history_screen.dart`, `screens/patient/profile_edit_screen.dart`, `wellness_tracking_screen.dart`.
