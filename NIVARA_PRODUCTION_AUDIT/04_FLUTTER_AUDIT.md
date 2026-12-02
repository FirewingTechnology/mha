# 04 — Mobile Applications Technical Audit (Flutter)

**Target**: `D:\mha\mha\mental_health_flutter\`  
**Framework**: Flutter SDK >=3.0.0 <4.0.0, Dart 3.11.x  
**Auditor**: Independent Principal Systems & Security Auditor  
**Date**: November 2026  

---

## 1. Executive Summary & Architecture Overview

The `mental_health_flutter` codebase provides the primary client interface for both **Patients** and **Healthcare Providers** (Doctors, Psychiatrists, Counselors).

### Architectural Structure:
The application is organized following a Feature-First Clean Architecture structure with legacy components:
```
lib/
├── config/        # Environment and API constants (AppConfig)
├── core/          # Cross-cutting concerns (network, router, socket, storage, theme)
├── features/      # Modular DDD feature modules (auth, discover, session, wallet, etc.)
├── models/        # Global domain models (some duplicated with features/*/data/models)
├── providers/     # State management providers
├── screens/       # Legacy screen widgets (doctor/, patient/, auth/)
├── services/      # HTTP & Socket service wrappers
└── shared/        # Shared presentation widgets
```

---

## 2. Patient & Professional Experience Audit

### 2.1. Patient Workflows
- **Onboarding & Splash**: [lib/features/auth/presentation/pages/splash_screen.dart](file:///d:/mha/mha/mental_health_flutter/lib/features/auth/presentation/pages/splash_screen.dart) verifies local token presence; if valid, routes to `PatientShell` (`AppRouter.shell`), else routes to `OnboardingScreen` or `WelcomeScreen`.
- **Navigation Shell**: [lib/core/router/patient_shell.dart](file:///d:/mha/mha/mental_health_flutter/lib/core/router/patient_shell.dart) implements an aesthetic frosted-glass bottom navigation bar providing access to:
  1. `HomeScreen`: Daily affirmations, active consultations, wellness shortcuts.
  2. `DiscoverScreen`: Search and filter doctors, psychiatrists, and coaches.
  3. `AICompanionScreen`: Interactive conversational mental health companion.
  4. `CommunityScreen`: Safe support groups and peer forums.
  5. `WalletScreen`: Displays current balance, transaction ledger, and Razorpay top-up modal.
  6. `ProfileScreen`: Personal health profile, medical history, e-prescriptions.
- **Consultation Experience**:
  - Live chat via `socket_io_client` with delivery and read receipt indicators.
  - Calling via ZegoCloud `zego_uikit_prebuilt_call`.
  - Floating reverse timer that displays affordable duration remaining based on real-time server ticks.

### 2.2. Professional / Doctor Workflows
- Located in `lib/screens/doctor/` and `lib/features/expert_dashboard/`.
- Capabilities:
  - Online/Offline toggle syncing live availability to backend Redis/MongoDB.
  - Incoming consultation alerts with 30-second countdown accept/reject modal.
  - Patient queue management.
  - E-prescription builder (prescribing medicines, dosages, and diagnostic advice).
  - Earnings dashboard and settlement requests.

---

## 3. Engineering Quality & Architectural Risks

### 3.1. State Management Fragmentation
Inspection of `pubspec.yaml` and source imports reveals **three competing state management libraries** actively included:
1. `flutter_riverpod: ^2.5.1` (intended modern standard)
2. `provider: ^6.1.5+1` (legacy provider used in older screens)
3. `get: ^4.6.6` (GetX navigation / state utilities used in select services)

**Risk**: Mixing multiple state paradigms causes unpredictable lifecycle handling, increased APK/bundle size, and cognitive friction for maintenance.

### 3.2. Duplicate Models & Import Inconsistencies
Inspection of `lib/config/app_config.dart` reveals duplicate imports:
```dart
import 'package:mental_health_flutter/features/auth/data/models/user_model.dart';
import 'package:mental_health_flutter/models/user_model.dart';
```
Similarly, `final_analyze.txt` documents **48 unused imports and 8 duplicate imports** across repositories (e.g. `ai_repository_impl.dart`, `chat_repository_impl.dart`, `wallet_repository_impl.dart`).

### 3.3. Routing Architecture
In `lib/core/router/app_router.dart`, only 10 top-level routes are mapped in `generateRoute`:
```dart
splash, login, register, registerProfessional, workspace, onboarding, welcome, shell, home, admin
```
Consultation chat, active video calling, prescription viewing, and appointment details are not registered in named routes; instead, they are pushed dynamically via ad-hoc `Navigator.push(context, MaterialPageRoute(...))`. While functional, this prevents deep-linking into specific consultations from push notifications or universal links.

---

## 4. Networking, Token Storage & Security

### 4.1. Secure Storage & Interceptors
- Tokens are persisted using `flutter_secure_storage: ^10.0.0` (KeyStore on Android, Keychain on iOS) in `lib/core/storage/secure_storage.dart`.
- `ApiClient` in `lib/core/network/api_client.dart` attaches `Authorization: Bearer <token>` on all requests.
- **401 Interception Loop**: When an HTTP 401 response is intercepted, `ApiClient` attempts a token refresh via `_refreshToken()`. If successful, the original request is cloned and retried.

### 4.2. Android & iOS Permissions
- **Android Manifest** (`android/app/src/main/AndroidManifest.xml`):
  Declares necessary telehealth permissions:
  - `android.permission.INTERNET`
  - `android.permission.CAMERA`
  - `android.permission.RECORD_AUDIO`
  - `android.permission.MODIFY_AUDIO_SETTINGS`
  - `android.permission.ACCESS_NETWORK_STATE`
  - `android.permission.VIBRATE`
  - `android.permission.POST_NOTIFICATIONS`

---

## 5. Static Analysis & Test Verification

### 5.1. Static Analysis Findings
- Analysis log (`final_analyze.txt`):
  - 0 syntax errors or compile-blocking fatal errors.
  - 48 unused import warnings.
  - 8 duplicate import warnings.
  - Deprecated member usage warnings (`profilesSampleRate` in Sentry, `value` in FormBuilder).
- Local sandbox verification of `dart analyze` command:
  - Executed: `dart analyze --no-fatal-warnings`
  - Result: **BLOCKED** by Windows OS sandbox permission boundary (`FileSystemException: Exists failed, path = 'C:\Users\Lenovo\AppData\Roaming\.dart-tool' (OS Error: Access is denied, errno = 5)`).

### 5.2. Test Coverage
- Existing unit tests in `test/`:
  - `test/chat_model_test.dart`
  - `test/consultation_models_test.dart`
  - `test/error_handler_test.dart`
  - `test/wallet_controller_test.dart`
  - `test/widget_test.dart`
- Tests cover model serialization and basic Riverpod controller state mutations.
- **Gap**: Missing end-to-end widget tests for live call handshakes, WebRTC failure recovery, payment callback handling, and mid-call low-balance UI prompts.
