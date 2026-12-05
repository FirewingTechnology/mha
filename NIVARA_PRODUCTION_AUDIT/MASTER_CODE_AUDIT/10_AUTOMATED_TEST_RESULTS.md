# 10 — Automated Test Results

**Audit Date:** 2026-12-05  
**Rule:** Exact observed commands, exit codes, and counts only. Skipped tests are never counted as passed.

---

## 1. Summary Table

| Application | Command Executed | Exit Code | Passed | Failed | Skipped / Issues | Duration | Environment |
|---|---|---:|---:|---:|---|---|---|
| `mental_health_backend` | `python -m pytest tests/ -q --tb=short` | `0` | **125** | 0 | **4 skipped**, 6 warnings | 32.91s | Local Windows Python 3.11 (SQLite/mocks; `LIVE_POSTGRES_URL` unset) |
| `mental_health_admin` | `npm run lint` (`eslint .`) | `0` | Pass | 0 | 0 warnings | <3s | Local Node |
| `mental_health_admin` | `npm run build` (`vite build`) | `0` | Pass | 0 | 1 bundle size warning (`2.15 MB`) | 3.72s | Local Vite 8.0.16 |
| `mental_health_admin` | Unit / E2E tests | N/A | 0 | 0 | **0 test files exist** | — | — |
| `nivara_web` | `.\node_modules\.bin\tsc.cmd --noEmit` | `0` | Pass | 0 | 0 errors | ~10s | Local TypeScript 5 |
| `nivara_web` | `npm run lint` (`eslint`) | `1` | Fail | **74 errors** | **72 warnings** (146 total) | ~12s | Local ESLint 9 |
| `nivara_web` | `npm run build` (`next build`) | `0` | Pass | 0 | 36/36 routes | ~20s | VPS Node v20.20.2 (`a840aac`) |
| `nivara_web` | Unit / E2E tests | N/A | 0 | 0 | **0 test files exist** | — | — |
| `mental_health_founder_app` | `flutter analyze --no-pub` | `1` | Fail | 0 | **6 info issues** | 39.6s | Local Flutter/Dart |
| `mental_health_founder_app` | `flutter test --no-pub` | `0` | **7** | 0 | 0 skipped | <2s | `InMemorySecureStorage` + `MockClient` |
| `mental_health_flutter` | `flutter analyze --no-pub` | `1` | Fail | 0 | **142 issues** (warnings + infos) | 111.7s | Local Flutter/Dart |
| `mental_health_flutter` | `flutter test --no-pub` | `0` | **20** | 0 | 0 skipped | ~3s | 5 unit/model/smoke test files |
