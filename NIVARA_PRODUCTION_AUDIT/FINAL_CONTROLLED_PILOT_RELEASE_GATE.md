# FINAL CONTROLLED PILOT RELEASE GATE

**Repository:** `D:\mha\mha\`  
**Branch:** `remediation/p0-blockers`  
**Target Commit:** `f9509628ddaa88977f636cc15cb5f0869236586d`  
**Audit Date:** 2026-12-02  

---

## 1. FINAL RELEASE DECISION

```
========================================================================================
  B. CONDITIONALLY READY — OWNER ACTION REQUIRED
========================================================================================
Core backend, financial ledger, and hybrid database architecture are sound and verified
against live PostgreSQL 18.7 (0 paise discrepancy across 116 wallets), but specific cloud
deployment, mobile release signing, linting, and physical device/browser verification
remain outstanding before a controlled clinical pilot can begin.
========================================================================================
```

- **Database Authority:** Remains **`MONGODB_PRIMARY`** (`CutoverManager` fails closed). Do **not** switch to `POSTGRES_PRIMARY` until staging cloud worker & reconciliation run cleanly.

---

## 2. Outstanding Blockers Register

| ID | Severity | Exact File / Target | Evidence | Impact | Required Fix | Verification Method |
| :--- | :---: | :--- | :--- | :--- | :--- | :--- |
| **BLK-01** | **CRITICAL** | `mental_health_backend/render.yaml` (`nivara-backend`, `nivara-outbox-worker`, `nivara-reconcile-ledger`) | Services defined in `render.yaml`, not yet deployed; `sync: false` secrets unprovisioned | No live staging/prod API or background outbox sync worker running | Provision Render secrets and deploy all 3 services | Hit `/health`, verify worker logs & daily cron `reconciled: true` |
| **BLK-02** | **CRITICAL** | `mental_health_flutter/android/app/build.gradle.kts:37-40` | `signingConfig = signingConfigs.getByName("debug")` | Cannot distribute signed production/pilot Android build; debug keys insecure | Configure release keystore & signing config; run `flutter build appbundle --release` | Inspect signed APK/AAB signature and install on physical device |
| **BLK-03** | **HIGH** | `mental_health_flutter/` & `mental_health_founder_app/` | `flutter test` timed out offline; 0 physical Android/iOS E2E runs | Mobile auth, wallet, booking, and Zego RTC unverified on real devices | Run `flutter test` with pub cache/network + full E2E on physical Android & iOS | Passing CI `flutter test` + signed device E2E test log |
| **BLK-04** | **HIGH** | `mental_health_admin/src/pages/*` | `npm run lint` failed with **73 ESLint errors**; 0 browser E2E runs | Uncaught lint errors & unverified admin approval/refund flows in browser | Fix 73 ESLint errors, add CI lint/build gate, run Playwright/browser E2E | `npm run lint` exits `0` + staging browser E2E pass |
| **BLK-05** | **HIGH** | `nivara_web/src/` | 0 `fetch`/`axios` API calls found; `next build` failed offline on Google Fonts | Website is static/mocked and unbuilt for production | Wire live API endpoints (where needed), run `npm run build` with network, deploy | `next build` exits `0` + staging URL smoke test |
| **BLK-06** | **HIGH** | `git remote origin` (`AmolLondhe1234/mha.git`) | `git push origin remediation/p0-blockers` failed (`permission denied`) | Local commit `f950962` not backed up to remote | Push branch using authenticated GitHub account | `git ls-remote origin remediation/p0-blockers` matches `HEAD` |
| **BLK-07** | **HIGH** | Clinical Safety & Legal (`crisis_risk_engine_routes.py`, DPDP, backups) | No formal clinical triage SLA review, legal sign-off, or DB backup restore drill | Regulatory/clinical liability in live patient pilot | Complete legal/clinical review & staging Mongo/PG backup restore test | Written clinical/legal sign-off + restore drill log |
