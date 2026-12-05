# 01 — Git & Repository Inventory

**Audit Date:** 2026-12-05  
**Repository Root:** `D:\mha\mha\`

---

## 1. Git State Verification

- **Current Branch:** `main` (and `stage` at identical commit)
- **Current HEAD:** `a840aac` (*fix(web): wire Hero, Button, and @theme inline to dynamic logo color themes*)
- **Remote:** `upstream` → `https://github.com/FirewingTechnology/mha.git` (fetch & push)
  - Note: `origin` (`AmolLondhe1234/mha.git`) was removed per owner request; `remediation/p0-blockers` was fast-forward merged into `main` and deleted.
- **Working Tree:** 1 modified build-artifact file (`M mental_health_flutter/android/build/reports/problems/problems-report.html`). No uncommitted source code changes.
- **Recent Commits (since `f950962`):**
  - `a840aac` fix(web): wire Hero, Button, and @theme inline to dynamic logo color themes
  - `ede85c7` feat(web): add logo-derived color theme switcher keeping emerald default
  - `9b12bfa` fix(web): improve footer text contrast and bottom spacing on dark background
  - `4a7f947` fix(ci): use latest stable Flutter SDK to satisfy Dart ^3.11.5
  - `1578f8a` chore(branding): apply official NIVARA logo and launcher icons across all apps
  - `fc57ab5` feat: add VPS staging deployment, GitHub Actions CI/CD, and Phase 8/9 readiness fixes
  - `f950962` feat(etl): add historical financial ledger backfill and case-insensitive parity reconciliation

---

## 2. Five-Application Inventory

| # | Application | Primary Stack | Source Inventory Summary | Automated Test Files |
|---:|---|---|---|---|
| 1 | `mental_health_backend/` | Python 3.11/3.12, FastAPI, MongoDB, PostgreSQL (SQLAlchemy/Alembic), Redis, Socket.IO | `app/main.py`, `app/services/` (~50+ route/service modules), `app/db/postgres/`, `app/db/mongo_outbox/`, `app/db/dual_write/`, `app/db/cutover/`, `app/utils/`, `alembic/versions/` (`0001`–`0006`) | 18 files in `tests/` + root E2E scripts |
| 2 | `mental_health_flutter/` | Flutter / Dart, Riverpod + Provider + GetX (hybrid), Dio + http, Socket.IO, Razorpay | 181 Dart files across `lib/features/` (20 feature modules), `lib/screens/` (legacy), `lib/services/` (13), `lib/providers/` (3), `lib/core/` | 5 files in `test/` |
| 3 | `mental_health_admin/` | React 19, Vite 8, Tailwind CSS, TanStack Query, Axios, Socket.IO, Recharts/ECharts | 30 page files in `src/pages/` (27 routed, 3 orphaned), `src/components/`, `src/api/axios.js`, `src/layouts/AdminLayout.jsx` | 0 test files |
| 4 | `mental_health_founder_app/` | Flutter / Dart, `http` | 5 Dart files (`main.dart`, `secure_storage_service.dart`, `auth_service.dart`, `login_screen.dart`, `dashboard_screen.dart`) | 1 file (`test/auth_service_test.dart`) |
| 5 | `nivara_web/` | Next.js 16.2.9 (Turbopack), React 19, TypeScript, Tailwind CSS v4 | 33 `page.tsx` routes under `src/app/`, `src/components/`, `src/lib/api.ts`, `src/lib/data.ts` | 0 test files |

---

## 3. CI/CD & Root Clutter

- **CI/CD Workflows (`.github/workflows/`):**
  - `nivara-ci-cd.yml` (runs `backend-ci`, `admin-ci`, `web-ci`, `flutter-ci`, and `deploy-vps` on `main` and `stage`)
  - `founder-app-ci.yml` (runs `flutter analyze`, `flutter test`, and APK build on `mental_health_founder_app/**`)
- **Repository Clutter:**
  - `mental_health_flutter/` root contains ad-hoc Python fix scripts (`apply_fixes.py`, `fix_api_service.py`, `delete_screens.py`), `analyze_*.txt`, `build_log.txt`, and `test_dio/`.
  - `mental_health_backend/` root contains standalone test/seed scripts (`sample.py`, `setup_test_data.py`, `test_app.py`, `v`) and `app/services/video_call_test_payment.html`.
