# 15 — Next Phase Implementation Plan & Remediation Roadmap

**Ecosystem**: NIVARA Platform  
**Auditor**: Independent Principal Systems Architect & CTO Reviewer  
**Date**: November 2026  

---

## 1. Roadmap Overview & Phasing Strategy

To transition NIVARA from its current staging state into a safe, reliable, and compliant controlled healthcare pilot, work must be executed in four disciplined phases:

```
┌─────────────────────────────────────────────────────────────┐
│ P0: CRITICAL LAUNCH BLOCKERS                                │  Timeline: 2–3 Days
│ (Security, Alerting, Cloud Sleep-Mode, Broken Integrations) │  Mandatory before ANY patient touches the system
└──────────────────────────────┬──────────────────────────────┘
                               ▼
┌─────────────────────────────────────────────────────────────┐
│ P1: REQUIRED BEFORE PILOT                                   │  Timeline: 1–2 Weeks
│ (Website API Sync, ESLint Cleanup, Zego Secrets, Admin Fixes│  Ensures commercial consistency & QA stability
└──────────────────────────────┬──────────────────────────────┘
                               ▼
┌─────────────────────────────────────────────────────────────┐
│ P2: CONTROLLED PILOT PHASE                                  │  Timeline: 4 Weeks
│ (200 Patients, 20 Clinicians, Live Telemetry, Backup Cron)  │  Observability, load monitoring, clinical triage
└──────────────────────────────┬──────────────────────────────┘
                               ▼
┌─────────────────────────────────────────────────────────────┐
│ P3: POST-PILOT ENTERPRISE HARDENING                         │  Timeline: 2–3 Months
│ (Unified User Table, Semantic Crisis NLP, Integer Paise)    │  Full commercial scale & enterprise SaaS
└─────────────────────────────────────────────────────────────┘
```

---

## 2. P0 — Critical Launch Blockers (Immediate Remediation)

These 4 items are non-negotiable. They must be resolved before onboarded patients or clinicians interact with the platform:

| Task ID | Task Description | Affected Project & File | Technical Implementation Details | Complexity |
| :--- | :--- | :--- | :--- | :---: |
| **P0-1** | **Rotate Cryptographic Keys & Remove Predictable Defaults** | `mental_health_backend/.env` | 1. Generate cryptographically random 64-byte JWE key (`openssl rand -base64 64`).<br>2. Generate 32-byte Fernet secret.<br>3. Remove `.env` from git tracking and inject via production secrets manager. | **S** |
| **P0-2** | **Patch Alert Manager Async Redis Calls** | `app/utils/alert_manager.py` | Add `await` to `redis.zadd()`, `redis.zremrangebyscore()`, `redis.zcard()`, `redis.exists()`, and `redis.setex()`. Verify alerts fire to webhook. | **S** |
| **P0-3** | **Upgrade Cloud Deployment to Continuous Compute** | `mental_health_backend/render.yaml` | Upgrade from `plan: free` to a paid continuous container plan (Render Standard / AWS ECS). Ensure zero cold starts; inject missing `SESSION_SECRET` and `JWE_SECRET_KEY`. | **S** |
| **P0-4** | **Fix FounderOS Admin Token Bug & Founder App Auth** | `admin/src/pages/FounderOS.jsx`, `founder_app/lib/screens/dashboard_screen.dart` | 1. In `FounderOS.jsx`, change `localStorage.getItem('token')` to `adminToken`.<br>2. In `mental_health_founder_app`, add login screen or inject admin JWT in `fetchAiInsights()`. | **M** |

---

## 3. P1 — Required Before Controlled Pilot

Complete before welcoming external pilot cohort:

| Task ID | Task Description | Affected Project & File | Technical Implementation Details | Complexity |
| :--- | :--- | :--- | :--- | :---: |
| **P1-1** | **Connect Public Website to Real Backend APIs** | `nivara_web/src/lib/data.ts`, `src/app/page.tsx` | Replace static expert fixtures in `data.ts` with dynamic fetching from `/api/professionals/discover`. Route booking buttons to authentication modal. | **L** |
| **P1-2** | **Resolve Frontend ESLint & React 19 Errors** | `nivara_web`, `mental_health_admin` | Fix 141 lint errors in Web and 73 errors in Admin. Refactor `useEffect` bodies to eliminate synchronous `setState` in `AIAssistant.tsx`, `MoodCalendar.tsx`, etc. | **M** |
| **P1-3** | **Configure Production ZegoCloud & Cloudinary Secrets** | `mental_health_backend/.env` | Replace placeholder credentials with verified production App ID and Server Secret for ZegoCloud video calls and Cloudinary image storage. | **S** |
| **P1-4** | **Implement Code-Splitting in Admin Portal** | `mental_health_admin/src/App.jsx` | Wrap router pages in `React.lazy()` and `Suspense` to split monolithic 2.15 MB JS chunk into on-demand route bundles (<400 kB each). | **M** |
| **P1-5** | **Repair Docker Compose for Local Development** | `mental_health_backend/docker-compose.yml` | Update environment variables to match current backend requirements (`SESSION_SECRET`, `SECRET_KEY`, `JWE_SECRET_KEY`); link a local MongoDB 7.0 container. | **S** |

---

## 4. P2 — Required During Controlled Pilot

Operated during the 4-week pilot:

1. **Automated Daily Database Backups**:
   Schedule `scripts/backup_mongo.sh` via cron to execute daily encrypted backups and upload compressed archives to an Amazon S3 / Cloudflare R2 bucket with 30-day lifecycle retention.
2. **Clinical Safety SLA & Triage Protocols**:
   Establish an operational rotation ensuring that any high-risk crisis event logged to `risk_logs` triggers an SMS/WhatsApp/Email dispatch to the on-call clinical supervisor if unacknowledged within 5 minutes.
3. **Pilot Cohort Onboarding**:
   Limit pilot to 200 registered users and 20 licensed clinicians. Provide direct concierge support and monitor Sentry exception rates daily.

---

## 5. P3 — Post-Pilot Enterprise Hardening

Longer-term architectural evolution:

1. **User Identity Consolidation**:
   Consolidate the 7 separate user collections (`patients`, `psychiatrists`, `counselors`, etc.) into a normalized `users` collection with role-based profile extensions.
2. **Semantic Crisis NLP Engine**:
   Augment the 13-keyword static filter with a contextual transformer-based sentiment and self-harm detection model to catch nuanced or disguised expressions of distress.
3. **FinTech Integer Paise Migration**:
   Convert all float-based currency fields in `wallet`, `wallet_transactions`, and `payments` to integer paise (1 INR = 100 paise) to permanently eliminate floating-point precision hazards.
4. **Digital Prescription Signing**:
   Integrate India Stack Aadhaar e-Sign or Class 3 digital signatures into generated PDF prescriptions to achieve full compliance with the Pharmacy Act and Telemedicine Guidelines 2020.
