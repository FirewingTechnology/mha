# 12 — Production Gap Register

**Ecosystem**: NIVARA  
**Auditor**: Independent Principal Systems & Security Auditor  
**Date**: November 2026  

---

## 1. Executive Summary

This register catalogs every defect, architectural vulnerability, missing integration, and operational gap discovered across the NIVARA codebase during the Phase 1 Read-Only Audit.

Each gap is classified by severity, business risk, and remediation complexity to inform the pilot launch decision.

---

## 2. Master Defect & Gap Register

### GAP-01: Predictable Encryption Keys in Committed Environment File
- **Severity**: **CRITICAL**
- **Affected Project**: `mental_health_backend`
- **File & Location**: `mental_health_backend/.env`, lines 8–11
- **Evidence**:
  `JWE_SECRET_KEY` and `FERNET_SECRET` decode to repetitive non-random sequences (`0123456789012345...`). `SECRET_KEY` is set to `nivara-jwt-production-auth-secret-key-2026`.
- **Business Impact**: Total compromise of patient health records, administrator impersonation, data breach liability under DPDP Act 2023.
- **Technical Impact**: Any entity with repository read access can mint arbitrary valid JWE tokens for any patient, doctor, or administrator.
- **Recommended Solution**: Rotate all cryptographic secrets immediately using cryptographically secure random byte generators (`openssl rand -base64 64`). Remove `.env` from git tracking and inject via cloud environment management.
- **Dependencies**: None.
- **Complexity**: **S**

---

### GAP-02: Silent Failure of Production Alerting Engine
- **Severity**: **CRITICAL**
- **Affected Project**: `mental_health_backend`
- **File & Location**: `app/utils/alert_manager.py`, lines 36, 38, 40, 46, 47
- **Evidence**:
  Async Redis client calls (`redis.zadd`, `redis.zremrangebyscore`, `redis.zcard`, `redis.exists`, `redis.setex`) are called without `await`. Captured via test warnings: `RuntimeWarning: coroutine 'Redis.execute_command' was never awaited`.
- **Business Impact**: Critical system incidents (500 error spikes, payment failures, brute force login attacks) fail to alert the operations team.
- **Technical Impact**: The sliding-window rate counters fail silently; no Slack/webhook alerts are ever dispatched.
- **Recommended Solution**: Add `await` to all async Redis operations in `alert_manager.py`.
- **Dependencies**: None.
- **Complexity**: **S**

---

### GAP-03: Render Cloud Deployment Configured on Sleep-Mode Free Tier
- **Severity**: **CRITICAL**
- **Affected Project**: `mental_health_backend`
- **File & Location**: `mental_health_backend/render.yaml`, lines 4–5
- **Evidence**:
  `plan: free`. Free tier instances spin down after 15 minutes of inactivity, causing 50–90 second cold start latency.
- **Business Impact**: A patient in acute crisis or initiating an urgent teleconsultation experiences connection timeout. Active consultations drop on instance restart.
- **Technical Impact**: Severe latency, dropped WebSockets, loss of transient Socket.IO room states.
- **Recommended Solution**: Upgrade deployment descriptor to a persistent container plan (e.g. Render Standard / Pro, AWS ECS, or Kubernetes) with minimum 2 replicas behind a load balancer.
- **Dependencies**: Cloud billing upgrade.
- **Complexity**: **S**

---

### GAP-04: Unauthenticated API Call in Founder Mobile App
- **Severity**: **HIGH**
- **Affected Project**: `mental_health_founder_app`
- **File & Location**: `lib/screens/dashboard_screen.dart`, lines 22–38
- **Evidence**:
  `fetchAiInsights()` executes raw `http.get(Uri.parse('$baseUrl/api/admin/ai/business-health'))` without an `Authorization: Bearer <token>` header.
- **Business Impact**: Executive team cannot use the companion app; screen perpetually displays connection failure.
- **Technical Impact**: FastAPI dependency `require_admin_permission` rejects request with HTTP 401/403.
- **Recommended Solution**: Implement an executive login screen and store the returned admin JWT token in secure storage; attach `Authorization` header to all HTTP requests.
- **Dependencies**: Backend auth routes.
- **Complexity**: **M**

---

### GAP-05: Token Key Inconsistency in Admin FounderOS Dashboard
- **Severity**: **HIGH**
- **Affected Project**: `mental_health_admin`
- **File & Location**: `src/pages/FounderOS.jsx`, lines 47, 63
- **Evidence**:
  `localStorage.getItem('token')` is queried, whereas the global admin authentication mechanism exclusively uses `adminToken`.
- **Business Impact**: The Founder OS analytics view and real-time telemetry socket fail to load metrics for administrators.
- **Technical Impact**: Requests pass `Authorization: Bearer null` and are rejected with HTTP 401.
- **Recommended Solution**: Standardize the token key across `FounderOS.jsx` to `adminToken` (or migrate to the shared `API` axios instance).
- **Dependencies**: None.
- **Complexity**: **S**

---

### GAP-06: Public Website Disconnected from Backend (100% Mock Data)
- **Severity**: **HIGH**
- **Affected Project**: `nivara_web`
- **File & Location**: Entire `src/` directory; `src/lib/data.ts`
- **Evidence**:
  Zero HTTP or Socket.IO requests exist across the website codebase. All doctors, ratings, fees, and reviews are static fixtures.
- **Business Impact**: Website visitors cannot discover real verified practitioners, register real accounts, or book consultations.
- **Technical Impact**: Disconnect between the marketing presence and the clinical platform.
- **Recommended Solution**: Connect the website's expert directory and booking flows to backend endpoints (`/api/professionals/discover`, `/api/register`).
- **Dependencies**: Backend API endpoints.
- **Complexity**: **L**

---

### GAP-07: Broken Linting & React 19 Violations in Web & Admin Portals
- **Severity**: **HIGH**
- **Affected Project**: `nivara_web`, `mental_health_admin`
- **File & Location**: 30+ components across both frontends
- **Evidence**:
  `npm run lint` failed with **141 problems in `nivara_web`** and **73 errors in `mental_health_admin`**. Includes React 19 `react-hooks/set-state-in-effect` violations.
- **Business Impact**: Frontend CI/CD automated deployments fail; potential cascading re-renders degrade client performance on mobile browsers.
- **Technical Impact**: Non-compliance with modern React 19 component lifecycles.
- **Recommended Solution**: Refactor `useEffect` bodies to eliminate synchronous `setState` calls; remove unused variables and escape HTML entities.
- **Dependencies**: None.
- **Complexity**: **M**

---

### GAP-08: Monolithic Un-chunked JavaScript Bundle in Admin Panel
- **Severity**: **MEDIUM**
- **Affected Project**: `mental_health_admin`
- **File & Location**: `dist/assets/index-CacVe5IP.js`
- **Evidence**:
  Vite production build emits a single monolithic chunk of **2,151.42 kB** (>2.1 MB).
- **Business Impact**: Slow initial dashboard load times on lower-bandwidth administrative connections.
- **Technical Impact**: Lack of code splitting for heavyweight chart libraries (`echarts`, `recharts`).
- **Recommended Solution**: Implement route-based lazy loading (`React.lazy()` and `Suspense`) in `App.jsx`.
- **Dependencies**: None.
- **Complexity**: **M**

---

### GAP-09: User Identity Fragmentation Across 7 Collections
- **Severity**: **MEDIUM**
- **Affected Project**: `mental_health_backend`
- **File & Location**: `app/database/mongo.py`, `app/utils/auth_guard.py`
- **Evidence**:
  User profiles are stored across `patients`, `psychiatrists`, `counselors`, `mentors`, `buddies`, `business_coaches`, and `admin`, requiring complex multi-alias queries.
- **Business Impact**: Risk of orphaned records, difficulty implementing cross-role features.
- **Technical Impact**: High query complexity, maintenance overhead in authentication dependencies.
- **Recommended Solution**: Introduce a unified `users` collection storing primary credentials and identity, with role-specific profiles linked via foreign keys.
- **Dependencies**: Database migration script.
- **Complexity**: **L**

---

### GAP-10: Crisis Detection Relies Exclusively on Static Keyword Matching
- **Severity**: **HIGH**
- **Affected Project**: `mental_health_backend`
- **File & Location**: `app/services/crisis_risk_engine_routes.py`, line 15
- **Evidence**:
  Detection uses a 13-item static keyword list (`CRISIS_KEYWORDS = ["suicide", "kill myself", ...]`) using substring matching.
- **Business Impact**: High false-negative risk (e.g. nuanced crisis expressions like "I can't take this pain anymore and want it to stop forever" are not detected).
- **Technical Impact**: Lack of semantic NLP or clinical assessment scoring.
- **Recommended Solution**: Augment the keyword filter with a validated zero-shot NLP sentiment classifier or dedicated clinical risk model with human-in-the-loop triage.
- **Dependencies**: ML/LLM classification service.
- **Complexity**: **L**

---

### GAP-11: Broken Docker Compose Configuration
- **Severity**: **MEDIUM**
- **Affected Project**: `mental_health_backend`
- **File & Location**: `mental_health_backend/docker-compose.yml`
- **Evidence**:
  Passes obsolete variables (`STRIPE_API_KEY`, `JWT_SECRET_KEY`); omits `SESSION_SECRET`, causing immediate startup crash.
- **Business Impact**: Developers cannot run local multi-container environments reliably.
- **Technical Impact**: `docker compose up` crashes on launch.
- **Recommended Solution**: Update `docker-compose.yml` with current environment variables and include a local MongoDB container.
- **Dependencies**: None.
- **Complexity**: **S**
