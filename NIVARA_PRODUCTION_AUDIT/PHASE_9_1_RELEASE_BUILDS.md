# PHASE 9.1 — RELEASE BUILDS REPORT

**Date:** 2026-12-04  

---

## 1. Release Build Status

| Application | Build / Check | Status | Notes |
| :--- | :--- | :--- | :--- |
| **`mental_health_flutter`** | Signed Staging APK | **BLOCKED — NOT BUILT** | `NIVARA_KEYSTORE_PATH` & signing credentials not provisioned; `build.gradle.kts` fails closed on release without keystore |
| **`mental_health_admin`** | `eslint .` & `vite build` | **PASSED (Local)**; Browser E2E **NOT EXECUTED** | 0 ESLint errors; `dist/` built cleanly; awaiting staging backend URL for browser E2E |
| **`nivara_web`** | `tsc --noEmit` & `next build` | **PASSED (Local with Network)**; Browser E2E **NOT EXECUTED** | 35 routes compiled; `experts/page.tsx` wired to `/api/doctors` & `/api/counselors`; demo/quiz pages remain static |
