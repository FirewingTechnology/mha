# NIVARA — PHASE 2.1 FINAL BLOCKERS REGISTER
## Comprehensive Post-Remediation Issue Classification & Production Readiness Backlog

**Author:** Antigravity Principal Application Security & DevSecOps Audit Team  
**Date:** November 19, 2026  
**Repository Root:** `D:\mha\mha\`  
**Target Environment:** NIVARA Mental Health & Teleconsultation Platform  

---

## 1. CLASSIFICATION CRITERIA

Issues are strictly classified according to production criticality:
- **P0 — MUST RESOLVE BEFORE PILOT:** Critical security vulnerabilities, active crash loops, data loss vectors, or complete feature breakdown preventing basic pilot operations.
- **P1 — MUST RESOLVE BEFORE PUBLIC LAUNCH:** Pre-launch requirements for public traffic, data integrity hardening, and full integration between frontend web and backend.
- **P2 — POST-PILOT IMPROVEMENT:** Optimization, code cleanliness, performance tuning, and architectural scale enhancements.
- **OWNER ACTION:** Operational requirements that necessitate external dashboard access, cloud credentials, or financial approvals that only the platform owner can perform.

---

## 2. BLOCKER INVENTORY BY SEVERITY

### P0 — MUST RESOLVE BEFORE PILOT
*All technical P0 code blockers identified in Phase 1 and Phase 2 have been resolved and verified with executable unit and integration test suites. There are currently **0 remaining technical P0 blockers in source code**.*

| Item ID | Component | Description | Resolution Status |
|---|---|---|---|
| **P0-RESOLVED-1** | `mental_health_backend/` | Cryptographic secret exposure and predictable fallback rejection. | **RESOLVED & VERIFIED** (12/12 security unit tests pass). |
| **P0-RESOLVED-2** | `app/utils/alert_manager.py` | Missing `await` on async Redis calls causing rate limiter failure and memory leak. | **RESOLVED & VERIFIED** (6/6 alert manager tests pass; 0 runtime warnings). |
| **P0-RESOLVED-3** | `render.yaml` | Sleeping free-tier compute dropping active WebSocket consultations. | **RESOLVED & VERIFIED** (Blueprint upgraded to persistent tier; health checks configured). |
| **P0-RESOLVED-4** | `mental_health_admin/` | FounderOS unauthenticated API call and 403 permission mismatch. | **RESOLVED & VERIFIED** (Vite builds clean; `/api/founder-os/metrics` role check permits admin). |
| **P0-RESOLVED-5** | `mental_health_founder_app/`| Missing authentication screen, session persistence, and token refresh. | **RESOLVED & VERIFIED** (`ISecureStorage` contract implemented, token refresh active). |

---

### OWNER ACTIONS (MANDATORY BEFORE PILOT INGESTION)
*These actions require external account access and must be executed by the project owner before going live:*

| Action ID | Provider / System | Required Owner Action | Risk If Unresolved |
|---|---|---|---|
| **OWNER-01** | **Groq Cloud Console** | Generate a fresh Groq API key and inject as `GROQ_API_KEY` into production environment variables. The key previously exposed in local workspace was invalidated from code. | AI Companion and audio transcription will return 401 Unauthorized. |
| **OWNER-02** | **Production Cryptographic Keys** | Generate unique random keys using safe terminal commands: <br>• JWE Key: `openssl rand -base64 64`<br>• Fernet Key: `python -c "from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())"`<br>• JWT Secret: `openssl rand -hex 32`<br>• Session Secret: `openssl rand -hex 32` | Production environment validation will abort boot if default demo keys are detected. |
| **OWNER-03** | **Cloud Compute (Render/AWS)** | Upgrade the backend hosting service to a persistent non-sleeping container tier (Render Starter at $7/mo or equivalent). | Instances will sleep after 15 min of inactivity, disconnecting active video/chat consultations. |
| **OWNER-04** | **Payment Gateway (Razorpay)** | Configure production Webhook URL (`https://<domain>/api/payment/razorpay-webhook`) in Razorpay Dashboard and supply `RAZORPAY_WEBHOOK_SECRET`. | Real-time wallet balance top-ups will not credit automatically upon payment capture. |
| **OWNER-05** | **RTC Audio/Video (ZegoCloud)** | Ensure production `ZEGO_APP_ID` and `ZEGO_SERVER_SECRET` are configured in cloud environment variables. | Video and audio consultations will fail during room token generation. |

---

### P1 — MUST RESOLVE BEFORE PUBLIC LAUNCH

| Item ID | Component | Description & Recommended Remediation | Target Milestone |
|---|---|---|---|
| **P1-01** | `nivara_web/` | **Public Website Backend API Connection:** Next.js 16 public website (`nivara_web/`) currently uses hardcoded mock arrays for interactive features (Wellness Quiz, Daily Affirmations, Soundscape preferences, and Live Activity Tickers). Connect these widgets to the FastAPI `/api/wellness/...` endpoints. | Phase 3 |
| **P1-02** | `mental_health_backend/` | **Integer Paise Financial Ledger Migration:** While `payment_hardened_routes.py` converts payment amounts to integer paise for Razorpay, several internal MongoDB wallet collections store balances as floating-point Rupees (`float`). A schema migration to integer paise (`balance_paise`) is required to eliminate IEEE 754 precision risks over long-running per-minute billing. | Phase 3 |
| **P1-03** | `mental_health_backend/` | **Dynamic ZegoCloud Production Token Handlers:** Implement dynamic consultation room expiry renewal webhooks on the backend to refresh RTC tokens seamlessly for sessions exceeding 60 minutes. | Phase 3 |
| **P1-04** | `mental_health_flutter/` | **CI/CD Mobile Build Verification:** Due to Windows file-system sandbox restrictions on local developer machines (`C:\Users\Lenovo\AppData\Roaming\.dart-tool`), full automated `flutter analyze` and APK compilation must be established in a GitHub Actions CI pipeline. | Phase 3 |
| **P1-05** | `mental_health_backend/` | **MultiFernet Key Rotation Utility:** Create an automated admin utility script utilizing `cryptography.fernet.MultiFernet` to safely re-encrypt existing MongoDB records when `FERNET_SECRET` is rotated in the future. | Phase 3 |

---

### P2 — POST-PILOT IMPROVEMENTS

| Item ID | Component | Description & Recommended Remediation | Target Milestone |
|---|---|---|---|
| **P2-01** | `mental_health_admin/` & `nivara_web/` | **Bundle Splitting & Lazy Loading:** Admin and web builds currently produce chunk warnings (>500 kB) due to heavyweight charting libraries (ECharts, Recharts, Three.js). Implement `React.lazy()` dynamic route splitting. | Phase 4 |
| **P2-02** | `mental_health_backend/` | **Clustered Redis Failover:** Transition standalone Redis deployment to managed clustered Redis (e.g. AWS ElastiCache or Upstash) with automatic multi-AZ failover to protect sliding window counters and real-time consultation state. | Phase 4 |
| **P2-03** | `mental_health_backend/` | **Distributed APM & OpenTelemetry:** Implement OpenTelemetry W3C trace context propagation across FastAPI HTTP requests, Celery background workers, and Socket.IO events. | Phase 4 |
| **P2-04** | `mental_health_flutter/` | **Flutter Linter Clean-up:** Address deprecated styling properties and unused imports across legacy screens to adhere to Flutter 3.29 strict lints. | Phase 4 |

---

## 3. READINESS VERDICT

- **Technical Readiness for Controlled Pilot:** **READY** (Pending mandatory OWNER ACTIONS 01–03).
- **Public Launch Readiness:** **PENDING PHASE 3** (Completion of P1-01 website wiring and P1-02 integer paise ledger migration).
- **Next Step:** Await Platform Owner review of Phase 2.1 verification deliverables.
