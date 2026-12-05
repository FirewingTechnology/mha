# 05 — Founder Mobile App Complete Code Audit (`mental_health_founder_app/`)

**Audit Date:** 2026-12-05  
**Scope:** `D:\mha\mha\mental_health_founder_app\` (5 Dart files in `lib/`, 1 test file)

---

## 1. Automated Checks

- `flutter analyze --no-pub`: **6 info issues** (exit code `1`, `39.6s`): `use_super_parameters`, `use_key_in_widget_constructors`, `library_private_types_in_public_api`, `deprecated_member_use` (`withOpacity` in `login_screen.dart:125`).
- `flutter test --no-pub`: **7 passed, 0 failed** (`test/auth_service_test.dart`, using `InMemorySecureStorage` and `http/testing.dart` `MockClient`).

---

## 2. Findings

1. **[Critical] In-Memory-Only Token Storage (`lib/services/secure_storage_service.dart:43-69`):**
   - `pubspec.yaml` has no `flutter_secure_storage` dependency. `SecureStorageService` stores tokens in `_isolatedSecureStore = {}` in RAM, so sessions are wiped whenever the OS terminates the app.
2. **[Critical] No Founder-Only Role Enforcement (`lib/services/auth_service.dart:61-97`):**
   - `login()` sends `'role': 'admin'` to `POST /api/login` and does not verify `data['role']` (`founder` / `super_admin`), allowing any standard admin to log in.
3. **[Critical] Missing FounderOS API Integration & Hardcoded Metrics (`lib/screens/dashboard_screen.dart`):**
   - Only calls `GET /api/admin/ai/business-health`; **does not** call `/api/founder-os/metrics` or Socket.IO telemetry.
   - `System Alerts` card (`L250`) is hardcoded to `'0 Critical'`.
   - Calls `http.get(...)` directly (`L52, L59`) instead of `AuthService`'s injected `http.Client`.
4. **[Critical] Missing `INTERNET` Permission in Release AndroidManifest (`android/app/src/main/AndroidManifest.xml`):**
   - `INTERNET` permission is only in `android/app/src/debug/AndroidManifest.xml`, which blocks all network calls in release APK builds.
5. **[High] Debug Signing on Release Build & Default App ID (`android/app/build.gradle.kts:23,35`):**
   - `release` buildType uses `signingConfigs.getByName("debug")` and `applicationId = "com.example.mental_health_founder_app"`.
6. **[Medium] Logout Header & Init Expiry (`lib/services/auth_service.dart:155-173`):**
   - `logout()` passes `refreshToken` in the `Authorization: Bearer` header; `init()` checks token non-emptiness without checking JWT `exp`.
