# NIVARA — PHASE 2 REMAINING BLOCKERS
## Inventory of Outstanding P1, P2 & Architectural Backlog Items

**Author:** Antigravity Engineering Audit Team  
**Date:** November 19, 2026  
**Repository Root:** `D:\mha\mha\`  
**Context:** Following the completion of P0 Critical Production Blocker Remediation, this document details all remaining P1 (High) and P2 (Medium) issues deferred to subsequent implementation phases.

---

## 1. SCOPE AND CLASSIFICATION

During Phase 2, strictly verified **P0 critical blockers** (security leaks, async event loop errors, deployment sleeping constraints, and broken authentication pathways) were remediated.

To prevent scope creep and protect working modules, the following P1 and P2 items were recorded in the Production Gap Register and deferred to subsequent phases.

---

## 2. HIGH PRIORITY ITEMS (P1 — PRE-PILOT REQUIREMENTS)

### P1-1: Public Website API Connection (`nivara_web/`)
- **Status:** Unresolved / Deferred.
- **Finding:** The Next.js 16 public website (`nivara_web/`) contains rich UI components (Interactive Breathing, Mood Calendar, Soundscapes, Live Metrics) that currently operate purely on hardcoded client-side mock data.
- **Impact:** While public visitors can interact with the client-side widgets, interactions do not persist to user accounts or sync with the backend wellness endpoints (`/api/wellness/...`).
- **Recommended Action (Phase 3):** Implement an API client in `nivara_web/src/lib/api.ts` connecting public contact, wellness quiz, and live metrics components to the FastAPI backend.

### P1-2: Integer Paise Currency Representation (`mental_health_backend/`)
- **Status:** Unresolved / Deferred.
- **Finding:** While `payment_hardened_routes.py` properly converts amounts to integer paise for Razorpay integration, several internal wallet and consultation balance fields in MongoDB remain stored as floating-point Rupees (`float`).
- **Impact:** Risk of rounding inaccuracies over thousands of per-minute micro-billing deductions.
- **Recommended Action (Phase 3):** Schedule a zero-downtime database migration to convert floating-point rupee balances into integer paise fields (`balance_paise`), accompanied by strict schema validation.

### P1-3: Dynamic ZegoCloud Production RTC Token Generator
- **Status:** Unresolved / Deferred.
- **Finding:** Currently, client applications can request temporary RTC tokens via backend routes, but production deployments need dynamic room permission validation and token expiry renewal handlers during 60+ minute consultations.
- **Recommended Action (Phase 3):** Deploy official server-side token generator with strict privilege checking for room entry and renewal webhooks.

### P1-4: Patient Mobile App Clean Build Verification (`mental_health_flutter/`)
- **Status:** Partially Blocked by Sandbox Boundaries / Deferred to Clean CI Environment.
- **Finding:** Due to local Windows OS file access restrictions (`C:\Users\Lenovo\AppData\Roaming\.dart-tool`), full local `flutter analyze` and `flutter build` runs require elevated sandbox bypass or standard CI/CD execution (e.g., GitHub Actions).
- **Recommended Action (Phase 3):** Establish automated GitHub Actions workflow (`.github/workflows/flutter-ci.yml`) to run `flutter analyze` and compile Android APKs in a clean, reproducible runner.

---

## 3. MEDIUM PRIORITY ITEMS (P2 — POST-PILOT ENHANCEMENTS)

### P2-1: ESLint and Bundle Optimization (`mental_health_admin/` & `nivara_web/`)
- **Status:** Deferred.
- **Finding:** Production builds currently generate warnings regarding chunk sizes exceeding 500 kB (due to heavy visualization bundles like ECharts and Three.js).
- **Recommended Action:** Implement React `React.lazy()` / dynamic imports for rarely accessed admin modules (e.g. `FraudEngine`, `GeographicIntelligence`) to split chunks below 300 kB.

### P2-2: Clustered Redis High Availability
- **Status:** Deferred.
- **Finding:** Current deployment manifests target a standalone Redis instance. If Redis restarts, active consultation rate limiters and sliding window alert counters reset.
- **Recommended Action:** Migrate to Upstash Redis or AWS ElastiCache with automatic multi-AZ failover for production scale.

### P2-3: Distributed Tracing & APM
- **Status:** Deferred.
- **Finding:** Structured JSON logging is implemented, but distributed trace propagation (OpenTelemetry / Jaeger) across frontend WebSockets, backend FastAPI, and Celery background workers is not yet active.
- **Recommended Action:** Inject W3C Trace Context headers into Flutter HTTP calls and Admin Axios interceptors.

---

## 4. RECOMMENDED NEXT STEPS

1. **Owner Configuration:** Project owner generates production cryptographic keys and rotates Groq API keys as detailed in `PHASE_2_REMEDIATION_REPORT.md`.
2. **Review & Approval:** Project leadership reviews Phase 2 report deliverables.
3. **Phase 3 Kickoff:** Following approval, begin Phase 3 addressing P1 items, focusing on `nivara_web` API integration and integer paise ledger validation.
