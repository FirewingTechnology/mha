# PHASE 11 — TEST EXECUTION REPORT

| Application | Command | Result | Notes |
| --- | --- | --- | --- |
| `mental_health_backend/` | `python -m pytest tests/test_phase10_p0_remediation.py -q` | **10 passed** (exit `0`) | Verified prior to P1 work |
| `mental_health_backend/` | `python -m pytest tests/test_phase11_p1_remediation.py -v` | **3 passed** (exit `0`) | 85/15 paise + approval middleware |
| `mental_health_backend/` | `python -m pytest tests/ -q --tb=short` | **138 passed, 4 skipped** (exit `0`) | Full suite after final edit |
| `mental_health_founder_app/` | `flutter test --no-pub` | **10 passed, 0 failed** (exit `0`) | Auth, secure storage, role gate, metrics |
| `mental_health_founder_app/` | `flutter analyze --no-pub` | **0 errors, 0 warnings, 7 infos** | Style infos only |
| `mental_health_flutter/` | `flutter test --no-pub` | **20 passed, 0 failed** (exit `0`) | Includes `widget_test.dart` |
| `mental_health_flutter/` | `flutter analyze --no-pub --no-fatal-infos` | **0 errors, 2 warnings, 140 infos** | Warnings in `lib/config/app_config.dart` |
| `mental_health_admin/` | `npm run lint` | **0 errors** (exit `0`) | ESLint clean |
| `mental_health_admin/` | `npm run build` | **Built** in 27.68s (exit `0`) | Vite production bundle |
| `mental_health_admin/` | `npm test` | **3 passed, 0 failed** (exit `0`) | `node --test tests/*.test.mjs` |
| `nivara_web/` | `.\node_modules\.bin\tsc.cmd --noEmit` | **0 errors** (exit `0`) | TypeScript clean |
| `nivara_web/` | `npm run lint` | **0 errors, 72 warnings** (exit `0`) | ESLint clean |
| `nivara_web/` | `npm run build` | **Built** 44 routes (exit `0`) | Next.js 16.2.9 Turbopack |
| Physical Mobile Devices | Zego audio/video & runtime permissions | **NOT EXECUTED** | No physical device attached |
| Staging VPS (`187.126.121.78`) | Controlled staging redeployment | **NOT EXECUTED** | Awaiting explicit owner approval |
