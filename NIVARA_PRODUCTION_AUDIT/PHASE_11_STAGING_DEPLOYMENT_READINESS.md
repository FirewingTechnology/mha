# PHASE 11 — STAGING DEPLOYMENT READINESS

## 1. Current Staging State
- **Hostinger Staging VPS**: `187.126.121.78`
- **Currently Deployed Commit**: `a840aac` (Phase 10 baseline)
- **Pending Local Changes**: Uncommitted Phase 10 & Phase 11 remediations across `mental_health_backend/`, `mental_health_flutter/`, `mental_health_founder_app/`, `mental_health_admin/`, `nivara_web/`, and `NIVARA_PRODUCTION_AUDIT/`.

## 2. Database & Environment Policy
- **Production Authority**: `MONGODB_PRIMARY` (unchanged).
- **Staging Isolation**: Dedicated staging databases/credentials must be used; no production data, secrets, or real-money Razorpay keys.
- **Legal Placeholders**: `nivara_web/src/app/privacy/page.tsx`, `terms/page.tsx`, and `refund/page.tsx` carry `[DRAFT — PENDING LEGAL & OWNER REVIEW]` notices.

## 3. Rollback Plan
1. Tag or record pre-deploy commit (`a840aac`) on staging VPS before updating.
2. Deploy via `git pull` / container rebuild on `stage` branch after owner commits and pushes approved Phase 11 changes.
3. If health checks fail (`/health`, `/api/founder-os/metrics`, web SSR `/` & `/experts`, admin `/`), revert VPS checkout to `a840aac` and restart services.

## 4. Approval Gate
- **Staging Redeployment**: Awaiting explicit owner authorization before pushing/deploying to `187.126.121.78`.
- **Production Deployment / DB Cutover**: Explicitly **OUT OF SCOPE / NOT AUTHORIZED**.
