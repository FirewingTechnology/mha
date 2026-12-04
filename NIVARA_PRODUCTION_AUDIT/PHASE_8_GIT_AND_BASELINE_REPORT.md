# PHASE 8 — GIT AND BASELINE REPORT

**Repository:** `D:\mha\mha\`  
**Branch:** `remediation/p0-blockers`  
**Phase 8 Baseline Commit:** `f9509628ddaa88977f636cc15cb5f0869236586d` (`f950962`)  
**Date:** 2026-12-02  

---

## 1. Stage 0 Baseline Verification

- **Current Branch:** `remediation/p0-blockers`
- **Baseline HEAD:** `f950962` (exact match to Phase 8 baseline before Phase 8 edits).
- **Pre-Phase 8 Working Tree:** Contained only the 11 untracked `FINAL_*.md` audit reports in `NIVARA_PRODUCTION_AUDIT/`.
- **Remote Push Status:**
  - `origin`: `https://github.com/AmolLondhe1234/mha.git` — push rejected earlier with `permission denied` (account/PAT permissions required).
  - `upstream`: `https://github.com/FirewingTechnology/mha.git` — untouched; no force-push executed.

## 2. Phase 8 Files Changed

- `.gitignore`: Added `*.jks`, `*.keystore`, `key.properties` to prevent accidental keystore/credential commits.
- `mental_health_flutter/android/app/build.gradle.kts`: Replaced release `debug` signing with environment/`key.properties` release signing + fail-closed `GradleException`.
- `mental_health_admin/src/components/wallet/AddWalletBalanceModal.jsx` & 9 `mental_health_admin/src/pages/*.jsx` files: Resolved all 73 ESLint `no-unused-vars` errors.
- `nivara_web/src/lib/api.ts` & `nivara_web/src/app/experts/page.tsx`: Wired expert directory to `GET /api/doctors` and `GET /api/counselors` with loading, error, and fallback states.
