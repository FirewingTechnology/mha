# 11 — Cross-Project Integration & End-to-End Journey Matrix

**Ecosystem**: NIVARA (5 Sub-Projects)  
**Auditor**: Independent Principal Systems & Security Auditor  
**Date**: November 2026  

---

## 1. System Integration Map

The diagram below maps the runtime communication paths and protocols between the five projects and external third-party services:

```
                            ┌────────────────────────────────────────┐
                            │               NIVARA WEB               │
                            │   (Next.js 16 / React 19 / Three.js)   │
                            └──────────────────┬─────────────────────┘
                                               │ [DISCONNECTED]
                                               │ Zero API calls (Mock data)
                                               ▼
┌─────────────────────────┐          ┌────────────────────────────────────────┐          ┌─────────────────────────┐
│   MENTAL HEALTH ADMIN   │◄─────────┤         MENTAL HEALTH BACKEND          ├─────────►│  FOUNDER DASHBOARD APP  │
│   (React 19 / Vite SPA) │ REST/WS  │  (FastAPI / Motor / Redis / Socket.IO) │ REST/WS  │      (Flutter Mobile)   │
└─────────────────────────┘          └──────────────────┬─────────────────────┘          └─────────────────────────┘
                                                        │                                             │
                                                        │ REST / WebSockets / ZegoRTC                 │ [BROKEN AUTH]
                                                        ▼                                             │ Unauthenticated GET
                                     ┌────────────────────────────────────────┐                       ▼
                                     │         MENTAL HEALTH FLUTTER          │                401 Unauthorized
                                     │     (Patient & Provider Mobile App)    │
                                     └──────────────────┬─────────────────────┘
                                                        │
                      ┌─────────────────────────────────┴─────────────────────────────────┐
                      ▼                                                                   ▼
       ┌─────────────────────────────┐                                     ┌─────────────────────────────┐
       │     RAZORPAY PAYMENT GW     │                                     │     ZEGOCLOUD TELEHEALTH    │
       │   (Order / Verify / Hooks)  │                                     │  (Video / Audio Signaling)  │
       └─────────────────────────────┘                                     └─────────────────────────────┘
```

---

## 2. End-to-End Journey Tracing

### Journey A: Patient Consultation & Care
```
[Registration] ──► [Auth (JWE)] ──► [Discover Experts] ──► [Wallet Top-up] ──► [Request Call] ──► [Active Consultation] ──► [Reverse Timer] ──► [Completion & Review]
```
- **Registration & Auth**: Verified. Patient registers via `multipart/form-data` with 18+ age validation; JWE token stored in `flutter_secure_storage`.
- **Discovery**: Mobile queries `/api/professionals/discover`; receives live experts with per-minute rates.
- **Wallet Top-Up**: Razorpay SDK opens; payment verification route `/api/payments/verify-callback` credits ledger and updates balance cache.
- **Consultation Handshake**: Patient requests chat/call (`/api/live_sessions/start`); server verifies wallet reserve (>= 5 mins or balance >= 1 min) and holds funds.
- **Active Call & Billing**: Reverse timer synchronizes every tick (`/api/live_sessions/ping`). If balance hits zero, session auto-terminates.
- **Completion**: Session marked `completed`; wallet hold finalized; funds credited to expert minus platform commission.
- *Status*: **FUNCTIONALLY OPERATIONAL IN BACKEND & FLUTTER**.

---

### Journey B: Healthcare Professional Lifecycle
```
[Registration] ──► [Credential Upload] ──► [Admin Verification] ──► [Online Toggle] ──► [Incoming Alert] ──► [Conduct Call] ──► [E-Prescription] ──► [Settlement]
```
- **Registration**: Doctor/Counselor registers credentials, degree, medical council registration number.
- **Admin Verification**: Profile appears in Admin `ProfessionalsHub.jsx`; admin approves profile and activates account status.
- **Availability**: Doctor toggles availability via Socket / REST; status stored in Redis presence and MongoDB.
- **Incoming Consultation**: Socket.IO delivers `incoming_session_request` with 30-second accept/reject countdown.
- **Prescription Builder**: Psychiatrist issues digital prescription via `/api/prescription/create`.
- *Status*: **FUNCTIONALLY OPERATIONAL**.

---

### Journey C: FinTech & Payment Flow
```
[Create Order] ──► [User Pays] ──► [Razorpay Signature] ──► [Verify Callback] ──► [Wallet Ledger Insert] ──► [Redis Balance Sync] ──► [Per-Min Call Debit]
```
- **Order Creation**: `/api/payments/create-order` creates order on Razorpay servers.
- **Signature Verification**: HMAC-SHA256 signature verification in `payment_hardened_routes.py`. Rejects forged or mismatched orders.
- **Atomic Credit**: MongoDB transaction writes to `payments` and inserts ledger credit into `wallet_transactions`.
- **Socket Notification**: Emits `wallet_recharged` event to user's personal socket room (`user:<userId>`).
- *Status*: **VERIFIED WITH 6/6 PASSING TESTS**.

---

### Journey D: Crisis Detection & Clinical Safety Escalation
```
[User Message] ──► [Crisis Keyword Scan] ──► [Risk Classification] ──► [Log to risk_logs] ──► [Return Helplines] ──► [Admin Safety Center] ──► [Clinical Review]
```
- **Detection**: Text analyzed in `crisis_risk_engine_routes.py`. If triggers found (`suicide`, `self harm`, etc.):
  - Sets `risk_level = "HIGH"` or `"MEDIUM"`.
  - Appends record to `risk_logs`.
  - Immediately returns verified 24/7 helplines (**Tele-MANAS 14416**, **KIRAN**, **Vandrevala**, **NIMHANS**).
- **Admin Safety Center**:
  - Event appears in real-time in Admin `SafetyCenter.jsx`.
  - Clinical admin updates status (`REVIEWING` -> `RESOLVED` or `ESCALATED`) with case notes.
- *Status*: **OPERATIONAL (Keyword Scan Only; Semantic NLP Missing)**.

---

### Journey E: Admin & Operations
```
[Admin Login] ──► [Audit Log Created] ──► [Session Monitor] ──► [User 360 Explorer] ──► [Refund Approval] ──► [Ledger Reversal]
```
- Admin logs in via `/api/login` with `role: "admin"`.
- Admin accesses `User360.jsx`, `SafetyCenter.jsx`, `RefundsManager.jsx`.
- Actions are recorded in `audit_logs` collection.
- *Status*: **VERIFIED OPERATIONAL**.

---

### Journey F: Founder Executive Intelligence
```
[Founder App Open] ──► [GET /api/admin/ai/business-health] ──► [Extract Health Score] ──► [Render Dashboard]
```
- **Point of Failure**: The mobile app calls `/api/admin/ai/business-health` with **no HTTP Authorization header**.
- Backend returns `401 Unauthorized` / `403 Forbidden`.
- Founder app catches error and displays connection failure screen.
- *Status*: **BROKEN INTEGRATION**.

---

### Journey G: Public Website Booking & Conversion
```
[Visit nivara.in] ──► [Browse Experts] ──► [Select Mood] ──► [Click Book / Login] ──► [Consultation]
```
- **Point of Failure**: Website has no backend API connectivity.
- Expert profiles are static fixtures in `data.ts`.
- Booking or login buttons redirect to `/admin-demo` or static forms.
- *Status*: **DISCONNECTED / MOCKED**.

---

## 3. Integration Defects & Mismatched Schemas Summary

| Finding ID | Originating Client | Target Backend API | Nature of Defect | Technical Cause & Fix |
| :--- | :--- | :--- | :--- | :--- |
| **INT-01** | `mental_health_founder_app` | `/api/admin/ai/business-health` | **Broken Authentication** | App lacks login flow and omits `Authorization: Bearer <token>` header. Add authentication screen and token storage. |
| **INT-02** | `mental_health_admin` (`FounderOS.jsx`)| `/api/founder-os/metrics` | **Token Key Inconsistency** | Reads `localStorage.getItem('token')` instead of `adminToken`. Update to `adminToken`. |
| **INT-03** | `nivara_web` | None | **Missing Integration** | Web client makes zero API requests. Connect `src/lib/data.ts` to `/api/professionals/discover`. |
| **INT-04** | `mental_health_flutter` | Push Notification Routes | **Route Parameter Inconsistency**| Inconsistent key naming across legacy routes (`doctorId` vs `psychiatristId` vs `expertId`). Normalized via `live_session_routes.py` alias lookups, but client requires standardization. |
