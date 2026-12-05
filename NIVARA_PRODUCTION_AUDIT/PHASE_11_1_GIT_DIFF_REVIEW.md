# PHASE 11.1 — GIT DIFF REVIEW

## 1. Branch & Commit State
- **Repository**: `D:\mha\mha\`
- **Current Branch**: `main` (checked out at `a840aac`)
- **Branch Alignment**: `main`, `stage`, `upstream/main`, and `upstream/stage` all point to `a840aac` (`fix(web): wire Hero, Button, and @theme inline to dynamic logo color themes`).
- **Commit History (last 5)**:
  - `a840aac` — `fix(web): wire Hero, Button, and @theme inline to dynamic logo color themes`
  - `ede85c7` — `feat(web): add logo-derived color theme switcher keeping emerald default`
  - `9b12bfa` — `fix(web): improve footer text contrast and bottom spacing on dark background`
  - `4a7f947` — `fix(ci): use latest stable Flutter SDK to satisfy Dart ^3.11.5`
  - `1578f8a` — `chore(branding): apply official NIVARA logo and launcher icons across all apps`

## 2. Changed-File Inventory
- **Modified tracked files**: `95` files (`1,758` insertions, `992` deletions) across:
  - `mental_health_backend/` (23 files: P0 wallet/Razorpay/settlement/appointment/outbox/auth fixes + P1 85/15 paise & approval middleware)
  - `mental_health_flutter/` (16 files: permissions, Zego call service, routing, refresh alignment, Step 2 registration, `dispose()`)
  - `mental_health_founder_app/` (10 files: `flutter_secure_storage`, role validation, `/api/founder-os/metrics`, `INTERNET` permission, generated plugin registrants)
  - `mental_health_admin/` (12 files: pagination, `isError` states, removal of mock KPIs/URLs, `package.json` test script)
  - `nivara_web/` (34 files: dynamic expert route, contact form, `openGraph` metadata, `wellness-quiz` fix, ESLint/TypeScript fixes)
- **Deleted files**: `0`
- **Untracked files**:
  - `NIVARA_PRODUCTION_AUDIT/MASTER_CODE_AUDIT/` (19 files)
  - `NIVARA_PRODUCTION_AUDIT/PHASE_10_*.md` (10 files)
  - `NIVARA_PRODUCTION_AUDIT/PHASE_11_*.md` (10 files)
  - `mental_health_admin/tests/admin_smoke.test.mjs`
  - `mental_health_backend/tests/test_phase10_p0_remediation.py`
  - `mental_health_backend/tests/test_phase11_p1_remediation.py`
  - `mental_health_flutter/lib/core/services/zego_call_service.dart`
  - `nivara_web/src/app/{corporate,faq,hospitals,privacy,refund,terms}/page.tsx`, `error.tsx`, `robots.ts`, `sitemap.ts`

## 3. Generated Artifact & Secret Check
- **Generated artifact spotted**: `mental_health_flutter/android/build/reports/problems/problems-report.html` is modified in the working tree (a tracked Gradle build report). Recommend excluding or running `git checkout -- mental_health_flutter/android/build/reports/problems/problems-report.html` only when the owner prepares the commit.
- **`.env` files**: Local `.env` / `.env.local` files exist in `mental_health_admin/`, `mental_health_backend/`, and `nivara_web/` and are ignored by Git (not in `git diff` or `git ls-files --others --exclude-standard`).
- **Secret scan on `git diff`**: `0` matches for live Razorpay keys, private keys, or credentialed database URIs.

## 4. Proposed Git Commands (DO NOT EXECUTE WITHOUT OWNER APPROVAL)
```powershell
git checkout -b staging/phase-11-verified
git checkout -- mental_health_flutter/android/build/reports/problems/problems-report.html
git add mental_health_backend/ mental_health_flutter/ mental_health_founder_app/ mental_health_admin/ nivara_web/ NIVARA_PRODUCTION_AUDIT/
git commit -m "chore(phase-11): P0/P1 security, financial integrity, and cross-app staging readiness"
# After owner approval:
git push -u upstream staging/phase-11-verified
```
- Preserves `main` and `stage` at `a840aac` until owner merges or deploys; no force-push; no push to production branch.
