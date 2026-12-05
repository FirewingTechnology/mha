# 03 — Flutter Mobile Application Audit (`mental_health_flutter/`)

**Audit Date:** 2026-12-05  
**Scope:** `D:\mha\mha\mental_health_flutter\` (181 Dart files in `lib/`, 5 test files)

---

## 1. Architecture & Tooling

- **Dual Architecture:** Mixes a newer Riverpod feature-first layer (`lib/features/` — 20 modules) with a legacy `provider`/`ChangeNotifier` + `http` layer (`lib/screens/`, `lib/providers/`, `lib/services/`), plus `get` in `pubspec.yaml` (3 state-management libraries, 2 HTTP clients).
- **Automated Checks:**
  - `flutter analyze --no-pub`: **142 issues** (warnings + infos, exit code `1`).
  - `flutter test --no-pub`: **20 passed, 0 failed** (`chat_model_test.dart`, `consultation_models_test.dart`, `error_handler_test.dart`, `wallet_controller_test.dart`, `widget_test.dart`).

---

## 2. Screen & Feature Audit Summary

### Implemented & Wired
- `SplashScreen`, `UniversalLoginScreen` *(Bug: Forgot Password at L461 shows SnackBar only)*, `OnboardingScreen` *(missing `_pageController.dispose()`)*, `WelcomeScreen`, `PatientShell` (6 tabs), `HomeScreen`, `DiscoverScreen`, `AICompanionScreen`, `WalletScreen` (Razorpay + ledger), `ProfileScreen` *(3 settings rows have empty `onTap: () {}` at L169)*, `ProfileEditScreen`, `ActiveConsultationScreen`, `ActiveSessionScreen`, `ChatRoomsScreen`, `ChatDetailScreen`, `ExpertDashboardScreen`, `ProviderShell`, `ProviderEarningsScreen`, `WellnessTrackingScreen`, `ProgressChartScreen`, `ProblemTypeFilterScreen`, `AssessmentScreen`, `AdminShell`.

### Partially Implemented / Stubs
- `PatientRegisterScreen` (`lib/screens/auth/patient_register_screen.dart:93-99`): Step 2 (`gender`, `dob`, `city`) collected in UI but not sent to `register()`.
- `ProfessionalRegisterScreen` (`lib/screens/auth/professional_register_screen.dart:45,129-135`): Step 2 & Step 3 KYC simulated/discarded.
- `WorkspaceSelectorScreen`: `workspaceId` not persisted (`L14`).
- `CategoriesScreen`: Pushes `'/discover'` (`L70`), which is undefined in `AppRouter.generateRoute`.
- `VideoCallScreen` & `AudioCallScreen`: UI stubs calling `endCall('temp-call-id', ...)` with **no Zego media stream**.
- `AssessmentsScreen`: Local hardcoded PHQ-9/GAD-7, not persisted to backend.
- `AIJournalScreen`: Local in-memory entries with fake `"sentiment": "Analyzed by AI"` (`L42`), controllers never disposed.

### Placeholder / Mock Screens
- `CommunityScreen` (`L47` empty FAB, hardcoded `Dr. Sarah Jenkins` webinars), `MoodTrackingScreen` (static `StatelessWidget`), `EmergencySupportScreen` (empty SOS `onTap` at `L80-82`), `WellnessScreen` (all 4 cards `onTap: () {}`), `ReferralsScreen` (hardcoded `'MHA-AMOL-2026'`), `RewardsScreen` (hardcoded `'1,250'` pts), `SettingsScreen` (empty `onTap`s, toggles not persisted), `BecomeExpertScreen` (empty `onPressed`), `ProviderScheduleScreen` (placeholder text), `ProviderClientsScreen` (hardcoded `_allClients`), `RecoveryJourneyScreen`, `RecoveryCoachScreen`, `SelfHealingHubScreen`, `WellnessFeedScreen`.

---

## 3. Critical Engineering & Platform Gaps

1. **[Critical] ZegoCloud Audio/Video Not Implemented:** `zego_uikit_prebuilt_call` and `zego_uikit_signaling_plugin` are in `pubspec.yaml` with **zero imports** in `lib/`.
2. **[High] Splash Routing Bug (`splash_screen.dart:40`):** Routes non-patient roles to `AppRouter.admin` instead of `ProviderShell`.
3. **[High] Token Refresh Mismatch & Unhandled Logout (`api_client.dart:77,89`):** `AppConfig.refreshTokenEndpoint` is `'/refresh-token'`, but `ApiClient._refreshToken()` posts to `'/token/refresh'` and leaves `// TODO: Navigate to Login` on failure.
4. **[High] Client-Side OpenAI / ElevenLabs Keys (`ai_chat_repository_impl.dart`, `ai_chat_controller.dart`):** Calls OpenAI directly from mobile client via `--dart-define=OPENAI_API_KEY`.
5. **[High] Hardcoded Razorpay Test Key Fallback:** `payment_service.dart:77` (`'rzp_test_1DP5mmOlF5G5ag'`) and `payments_controller.dart:58` (`'rzp_test_YOUR_KEY_HERE'`).
6. **[High] Missing Mobile Permissions & Cleartext Traffic:**
   - `AndroidManifest.xml` has `android:usesCleartextTraffic="true"` and lacks `CAMERA`, `RECORD_AUDIO`, `MODIFY_AUDIO_SETTINGS`, `BLUETOOTH`, `POST_NOTIFICATIONS`.
   - `ios/Runner/Info.plist` lacks `NSCameraUsageDescription`, `NSMicrophoneUsageDescription`, `NSPhotoLibraryUsageDescription`.
   - `build.gradle.kts:46` still uses `applicationId = "com.example.mental_health_flutter"`.
