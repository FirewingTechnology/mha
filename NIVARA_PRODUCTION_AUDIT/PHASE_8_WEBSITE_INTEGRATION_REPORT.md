# PHASE 8 — WEBSITE INTEGRATION REPORT (`nivara_web`)

**Application:** `nivara_web/` (Next.js 16.2.9 / React 19 / TypeScript)  
**Date:** 2026-12-02  

---

## 1. Backend API Integration Implemented

- **New API Client (`nivara_web/src/lib/api.ts`):**
  - Connects to `NEXT_PUBLIC_API_BASE_URL` (default `https://mental-health-backend-5mt2.onrender.com`) using verified public backend contracts:
    - `GET /api/doctors?limit=50`
    - `GET /api/counselors?limit=50`
  - Normalizes backend documents into `PublicExpert` DTOs with graceful offline/error fallback (`source: "live" | "fallback"`).
- **Expert Directory (`nivara_web/src/app/experts/page.tsx`):**
  - Replaced static-only initialization with `fetchPublicExperts()` on mount, adding explicit **loading**, **offline/error + Retry**, and **empty** states.
- **Honest Scope Disclosure:** Other informational/demo pages (e.g., `admin-demo`, `expert-demo`, `wellness-quiz`, `assessments`) remain client-side/static and are not claimed as backend-integrated.

## 2. Build & Type-Check Verification

| Check | Command | Result |
| :--- | :--- | :--- |
| **TypeScript (`tsc --noEmit`)** | `npx tsc --noEmit` in `nivara_web/` | **PASSED (`EXIT: 0`)** |
| **Offline Sandbox Build** | `npm run build` (sandboxed) | **FAILED** (`next/font/google` could not fetch `Inter`/`Outfit` without network) |
| **Network-Enabled Build** | `npm --prefix D:\mha\mha\nivara_web run build` (`BypassSandbox: true`) | **PASSED (`EXIT: 0`)** — all 35 routes compiled & prerendered |
| **Browser E2E / Live Deploy** | — | **NOT EXECUTED** (awaiting staging URL deployment) |
