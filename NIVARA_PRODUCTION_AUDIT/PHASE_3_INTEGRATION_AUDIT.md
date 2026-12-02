# NIVARA — PHASE 3 INTEGRATION AUDIT & SYSTEM ARCHITECTURE
**Document Version:** 1.0.0  
**Audit Date:** November 19, 2026  
**Auditor Roles:** Senior Full-Stack Architect, API Security Engineer, DevOps Lead  
**Branch:** `remediation/p0-blockers`  
**Repository Root:** `D:\mha\mha\`  

---

## 1. PURPOSE & CROSS-SYSTEM SCOPE

This audit provides an evidence-based assessment of all five NIVARA systems, examining API contracts, network communication, authentication handshakes, real-time protocols, and frontend-backend synchronization:

1. `mental_health_backend/` (FastAPI Core Engine)
2. `mental_health_flutter/` (Patient & Professional Mobile Applications)
3. `mental_health_admin/` (Administrative, Safety & Operations Web Portal)
4. `mental_health_founder_app/` (Executive Intelligence Mobile Application)
5. `nivara_web/` (Public Marketing & Educational Portal)

---

## 2. CROSS-PROJECT INTEGRATION MATRIX & ACTUAL STATUS

| Client Project | Target Backend Endpoints | Transport Protocol | Authentication Model | Verification Status | Defect / Limitation |
|---|---|---|---|---|---|
| `mental_health_flutter/` (Patient) | `/api/v1/auth/*`, `/api/live_sessions/*`, `/api/payments/*` | REST / HTTPS & Socket.IO (`/socket.io`) | Bearer JWT (SecureStorage) | **VERIFIED** | Android release APK verified; iOS requires macOS runner host. |
| `mental_health_flutter/` (Doctor) | `/api/v1/auth/*`, `/api/live_sessions/set_status`, `/api/live_sessions/accept` | REST / HTTPS & Socket.IO (`/socket.io`) | Bearer JWT (SecureStorage) | **VERIFIED** | Registration gated by clinical admin approval. |
| `mental_health_admin/` | `/api/admin/*`, `/api/admin/safety/*`, `/api/admin/professionals/*` | REST / HTTPS | Bearer JWT (`adminToken` in localStorage) | **VERIFIED** | Vite production build passing (3,410 modules in 4.75s). |
| `mental_health_founder_app/` | `/api/founder-os/*`, `/api/founder-os/metrics`, `/api/v1/auth/refresh` | REST / HTTPS | RFC 7518 JWE `A256CBC-HS512` (SecureStorage) | **VERIFIED** | Concurrency-safe refresh mutex verified via unit tests. |
| `nivara_web/` | Marketing pages, Static FAQs, Simulated Tools | Static SSR / Client-side React | None (Decoupled showcase) | **DECOUPLED** | Static marketing showcase; interactive widgets use simulated local state. |

---

## 3. PROJECT-BY-PROJECT INTEGRATION AUDIT

---

### 3.1. Public Website (`nivara_web/`) Deep-Dive

#### 1. Architectural Role
`nivara_web/` is built on Next.js 16 (Turbopack) with TailwindCSS and Framer Motion. It serves as the public marketing landing page, product tour, category browser, and interactive wellness awareness hub.

#### 2. Findings on API Integration & Backend Connectivity
- **Source Files Inspected**:
  - `src/app/become-expert/page.tsx`
  - `src/components/ui/AIAssistant.tsx`
  - `src/components/widgets/AICompanionPreview.tsx`
  - `src/app/admin-demo/page.tsx`
  - `src/app/expert-demo/page.tsx`
  - `src/app/users/page.tsx`
- **Evidence**:
  - `src/components/ui/AIAssistant.tsx` lines 36-53:
    ```typescript
    // Mock AI Response
    setTimeout(() => {
      let response = "I'm here to help you navigate the NIVARA ecosystem...";
      const lowerInput = input.toLowerCase();
      if (lowerInput.includes('wallet')) { ... }
    ```
  - `src/components/widgets/AICompanionPreview.tsx` lines 39-48:
    ```typescript
    // Mock AI response
    setTimeout(() => {
      const aiMsg: Message = { content: "I hear you. It's completely normal to feel that way..." };
    ```
  - `src/app/become-expert/page.tsx` lines 47-48:
    `<Button variant="primary" size="lg">Apply Now</Button>` renders without a form handler or backend submission endpoint.
  - `src/app/admin-demo/page.tsx` & `src/app/expert-demo/page.tsx`:
    Displays hardcoded static metric cards (e.g. `Total Platform Users: 24,592`, `Daily Revenue: ₹4.2L`, `Today's Earnings: ₹4,250`) for marketing presentation.
- **Risk**:
  - If users expect `nivara_web` to provide patient consultations or doctor onboarding, submissions will not reach the backend.
- **Pilot Strategy & Classification**:
  - **Classification**: **P1 (Post-Pilot Integration)**.
  - **Controlled Pilot Recommendation**: For the controlled pilot, all live patient consultations and doctor operations are conducted via `mental_health_flutter/` and `mental_health_admin/`. `nivara_web/` is deployed strictly as an informational and brand marketing portal with download links pointing to the mobile apps.

---

### 3.2. Administrative Web Portal (`mental_health_admin/`)

#### 1. Architectural Role
React 18 SPA built with Vite, TailwindCSS, TanStack React Query, and Lucide icons. Provides clinical operations, provider credentialing, safety triage, financial reconciliation, and audit log analysis.

#### 2. Key Integration Points Verified
- **API Client**: [mental_health_admin/src/api/axios.js](file:///D:/mha/mha/mental_health_admin/src/api/axios.js) targets `VITE_API_URL` with automatic Bearer token injection and 401 redirect handling.
- **Safety Center**: [mental_health_admin/src/pages/SafetyCenter.jsx](file:///D:/mha/mha/mental_health_admin/src/pages/SafetyCenter.jsx) communicates directly with `/api/admin/safety/events` and `/api/admin/safety/events/{id}/status`.
- **Professionals Hub**: [mental_health_admin/src/pages/ProfessionalsHub.jsx](file:///D:/mha/mha/mental_health_admin/src/pages/ProfessionalsHub.jsx) communicates with `/api/admin/professionals/{role}` and `/api/admin/professionals/{role}/{id}/approve`.
- **Build Evidence**:
  - Command: `cd mental_health_admin; npm run build`
  - Result: **3,410 modules transformed in 4.75s (Exit 0)**.

---

### 3.3. Founder Mobile App (`mental_health_founder_app/`)

#### 1. Architectural Role
Flutter executive app for founders and C-suite leadership to track high-level platform health, live session volume, and monthly recurring revenue (MRR).

#### 2. Key Integration Points Verified
- **Authentication**: Uses RFC 7518 JWE tokens (`A256CBC-HS512`).
- **Secure Storage**: Tokens stored exclusively in Android Keystore / iOS Keychain via `flutter_secure_storage`.
- **Refresh Mutex**: [auth_service.dart](file:///D:/mha/mha/mental_health_founder_app/lib/services/auth_service.dart) implements `Completer<bool>? _refreshCompleter` to prevent concurrent token refresh race conditions.
- **CI Pipeline**: [.github/workflows/founder-app-ci.yml](file:///D:/mha/mha/.github/workflows/founder-app-ci.yml) builds and verifies Android release APKs on push.

---

### 3.4. Patient & Professional Mobile App (`mental_health_flutter/`)

#### 1. Architectural Role
The primary consumer-facing and clinician-facing Flutter application. Features include Astrotalk-style reverse timer, ZegoUIKit audio/video calling, real-time Socket.IO chat, Razorpay wallet recharges, and clinical onboarding.

#### 2. Key Integration Points Verified
- **Socket Manager**: Real-time Socket.IO client configured with auto-reconnection and event buffering.
- **Zego RTC Integration**: Server generates signed tokens via `app/utils/zego_utils.py`; mobile app passes tokens to ZegoUIKit for room join.
- **Professional Registration Flow**: [professional_register_screen.dart](file:///D:/mha/mha/mental_health_flutter/lib/screens/auth/professional_register_screen.dart) submits professional background and routes to a "Pending Review" screen.
- **Backend Gating**: Backend enforces `isApproved: False` on registration, blocking unverified providers from going online until approved.

---

### 3.5. Backend API & Engine (`mental_health_backend/`)

#### 1. Architectural Role
FastAPI backend powering all business logic, database operations (MongoDB Atlas / Motor), distributed locks & counters (Redis), real-time signaling (python-socketio), and AI inference (Groq Cloud).

#### 2. Integration Hardening Verified in Phase 3
1. **Strict CORS Enforcement**: Removed wildcard `CORSMiddleware`, activating strict domain whitelist (`ALLOWED_ORIGINS`).
2. **Clinical Safety Provider Gating**: Unapproved professionals blocked from going online (`/set_status`) or receiving consultation requests (`/request`).
3. **Database Performance & Idempotency**: Verified uniqueness constraints and duplicate prevention across `processed_webhooks` and `payments`.
4. **Test Suite Verification**:
   - Command: `pytest tests/test_security_config.py tests/test_alert_manager.py tests/test_founder_auth_e2e.py tests/test_payment_hardening.py tests/test_pilot_e2e_integration.py -v`
   - Result: **49 / 49 PASSED in 11.89s (100% Pass Rate)**.
