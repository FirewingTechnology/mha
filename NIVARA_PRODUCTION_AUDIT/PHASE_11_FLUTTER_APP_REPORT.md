# PHASE 11 — FLUTTER PATIENT/PROVIDER APP REPORT

## 1. Scope & Changes (`mental_health_flutter/`)
- **Android & iOS Permissions / Security**:
  - Updated `android/app/src/main/AndroidManifest.xml`: added `CAMERA`, `RECORD_AUDIO`, `MODIFY_AUDIO_SETTINGS`, `BLUETOOTH`, `BLUETOOTH_CONNECT`, `WAKE_LOCK`, `POST_NOTIFICATIONS`, `ACCESS_NETWORK_STATE`; removed `usesCleartextTraffic="true"`; set app label to `NIVARA`.
  - Updated `ios/Runner/Info.plist`: added `NSCameraUsageDescription`, `NSMicrophoneUsageDescription`, `NSPhotoLibraryUsageDescription`.
- **Zego Call Integration**:
  - Created `lib/core/services/zego_call_service.dart` (`ZegoCallService.requestCallPermissions` + `ZegoUIKitPrebuiltCall`) and wired it into `lib/screens/patient/video_call_screen.dart` and `lib/screens/patient/audio_call_screen.dart`.
  - Added `SecureStorage.getUser()` in `lib/core/storage/secure_storage.dart` to supply user metadata to call screens safely.
- **Routing, Token Refresh & Lifecycle**:
  - Fixed `lib/features/auth/presentation/pages/splash_screen.dart` non-patient routing to `ProviderShell(role: role)` vs `AppRouter.admin`.
  - Aligned `AppConfig.refreshTokenEndpoint = '/token/refresh'` and `ApiClient._refreshToken` (`onSessionExpired` callback).
  - Added `dispose()` to `lib/features/auth/presentation/pages/onboarding_screen.dart` and `lib/screens/patient/ai_journal_screen.dart`.
  - Wired Step 2 registration fields (`gender`, `dob`, `city`) from `lib/screens/auth/patient_register_screen.dart` through `AuthController`, `AuthRepositoryImpl`, `AuthProvider`, and `AuthService`.

## 2. Verification
- `flutter test --no-pub`: `20 passed, 0 failed` (exit `0`).
- `flutter analyze --no-pub --no-fatal-infos`: `0` errors (2 pre-existing `unused_import` warnings in `lib/config/app_config.dart`, 140 `info` hints).
- Physical Android/iOS device call & permission testing: **NOT EXECUTED** (no physical device attached).
