# PHASE 11.6 — FRONTEND DEPLOYMENT READINESS

## 1. Web Applications
- **Admin Dashboard (`mental_health_admin/`)**:
  - Vite + React production bundle (`npm run build`), `eslint`, and `node --test` (`3/3` passed) verified in Phase 11.1.
  - Env vars: `VITE_API_URL`, `VITE_SOCKET_URL`.
- **Marketing Website (`nivara_web/`)**:
  - Next.js 16.2.9 (`tsc --noEmit`, `eslint`, `next build` across all 44 routes) verified in Phase 11.1.
  - Env vars: `NEXT_PUBLIC_API_URL`, `NEXT_PUBLIC_SOCKET_URL`.

## 2. Mobile Applications
- **Patient / Provider App (`mental_health_flutter/`)**:
  - `flutter test --no-pub`: **25 passed, 0 failed**; `flutter analyze --no-pub --no-fatal-infos`: **0 errors** (144 pre-existing warnings/infos).
  - Token storage: `FlutterSecureStorage` (`SecureStorage`).
  - Android permissions: `CAMERA`, `RECORD_AUDIO`, `MODIFY_AUDIO_SETTINGS`, `BLUETOOTH`, `BLUETOOTH_CONNECT`, `WAKE_LOCK`, `POST_NOTIFICATIONS`, `ACCESS_NETWORK_STATE`; `usesCleartextTraffic="true"` removed.
  - **Build-time Staging Override Required**: `AppConfig.baseUrl` defaults to `https://mental-health-backend-5mt2.onrender.com`; staging builds MUST pass `--dart-define=API_BASE_URL=https://nivara-api.187.126.121.78.nip.io`.
  - **Android Signing & App ID Note**: `android/app/build.gradle.kts` still uses `applicationId = "com.example.mental_health_flutter"` and falls back to `debug` signing if release keystore properties are not supplied.
- **Founder App (`mental_health_founder_app/`)**:
  - `flutter test --no-pub`: **10 passed, 0 failed**; `0` analyzer errors (verified in Phase 11.1).
