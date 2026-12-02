# 05 — Admin Operations & Executive Dashboard Audit

**Targets**:
1. `D:\mha\mha\mental_health_admin\` (React 19 + Vite Operational Portal)
2. `D:\mha\mha\mental_health_founder_app\` (Flutter Executive Dashboard)

**Auditor**: Independent Principal Systems & Security Auditor  
**Date**: November 2026  

---

## 1. Executive Summary

The administrative and executive tooling provides operational oversight across clinical quality, provider credentialing, crisis response, financial reconciliation, and business intelligence.
- `mental_health_admin` is an extensive, functionally mature React application containing **29 dedicated view modules**.
- `mental_health_founder_app` is a lightweight Flutter companion designed to provide executive KPI tracking on mobile.

---

## 2. Admin Portal Audit (`mental_health_admin`)

### 2.1. Routing & Module Inventory
Configured in `src/App.jsx` with authentication guard checking `localStorage.getItem('adminToken')`:

| Module Category | Page Component | Primary API Endpoint | Status & Data Integrity |
| :--- | :--- | :--- | :--- |
| **Overview & Realtime** | `Dashboard.jsx`, `Realtime.jsx` | `/api/admin/v2/analytics/overview` | Functional. Connects to backend analytics endpoints. |
| **Live Telehealth Monitor**| `LiveSessionMonitor.jsx` | `/api/live_sessions/active` | Real-time session monitoring with active participant counts. |
| **User & Patient 360** | `UserDirectory.jsx`, `User360.jsx` | `/api/admin/users`, `/api/patients/{id}` | Real data. Displays complete user timelines, consult logs, and ledger balance. |
| **Provider Credentialing** | `ProfessionalsHub.jsx` | `/api/professionals` | Full management for Psychiatrists, Counselors, Mentors, and Buddies. |
| **Financial Operations** | `FinanceExplorer.jsx`, `RefundsManager.jsx` | `/api/admin/finances`, `/api/payments/refund` | Direct ledger access, refund approvals, and Razorpay transaction lookup. |
| **Clinical Safety & Crisis**| `SafetyCenter.jsx` | `/api/admin/safety/events` | Real-time review of flagged crisis events with status updates (`REVIEWING`, `RESOLVED`, `ESCALATED`). |
| **Fraud & Risk** | `FraudEngine.jsx`, `ComplianceExplorer.jsx` | `/api/admin/fraud/rules`, `/api/admin/compliance/audit` | Rule definition, suspicious top-up monitoring, and audit log analysis. |
| **Executive Intelligence**| `FounderOS.jsx`, `FounderAI.jsx` | `/api/founder-os/metrics`, `/api/admin/v2/analytics/ai-summary` | Mixed. See Section 2.3 for critical bugs and simulation findings. |

### 2.2. Build & Static Analysis Verification
- **Vite Production Build Execution**:
  - Command: `npm run build` in `mental_health_admin`
  - Result: **SUCCESS (Exit Code 0)**.
  - Metrics: 3,410 modules transformed in 25.28s.
  - Output Bundle: `dist/assets/index-CacVe5IP.js` (2,151.42 kB / 663.81 kB gzip).
  - *Observation*: Monolithic JavaScript bundle exceeds recommended 500 kB limit. Dynamic imports (`React.lazy`) should be introduced to split heavy chart libraries (`echarts`, `recharts`).
- **ESLint Execution**:
  - Command: `npm run lint` in `mental_health_admin`
  - Result: **FAILED (Exit Code 1) with 73 errors**.
  - Defect: Primarily strict `no-unused-vars` flags triggered by legacy `import React from 'react'` and unreferenced destructured props (`pagination`, `isLoading`).

### 2.3. Critical Administrative Defects & Findings

#### Finding A-01: Token Key Inconsistency in `FounderOS.jsx`
- **Location**: `src/pages/FounderOS.jsx`, lines 47 and 63.
- **Defect**: The file queries `localStorage.getItem('token')`:
  ```javascript
  const token = localStorage.getItem('token');
  const res = await axios.get(`${API_URL}/api/founder-os/metrics`, {
    headers: { Authorization: `Bearer ${token}` }
  });
  ```
- **Root Cause**: The global authentication mechanism (`App.jsx` and `src/api/axios.js`) exclusively writes and reads `adminToken`.
- **Impact**: In `FounderOS.jsx`, `token` is `null`. The HTTP request passes `Authorization: Bearer null` and fails immediately with `401 Unauthorized`.

#### Finding A-02: Simulated AI Insights (`FounderAI.jsx` & Backend)
- **Location**: Backend `admin_analytics_routes.py` lines 200–230, rendered by `FounderAI.jsx`.
- **Defect**: The endpoint `/api/admin/v2/analytics/ai-summary` claims to provide dynamic AI insights. However, inspection of the backend implementation reveals:
  ```python
  # In a real scenario, this would call LLM (e.g. Gemini) with all the above stats.
  # We will mock the AI output for the endpoint structure, but it uses real data dynamically.
  ```
  The executive summary text and suggestions are hardcoded static strings; only patient counts and revenue numbers are formatted into predefined template slots.

---

## 3. Executive Founder Mobile App Audit (`mental_health_founder_app`)

### 3.1. Purpose & Implementation
The founder app is a single-screen Flutter application designed to give the leadership team instant visibility into the platform's AI Health Score (0–100), 30-day revenue forecast, and operational runway.

### 3.2. Critical Defect: Unauthenticated API Call
- **Location**: `lib/screens/dashboard_screen.dart`, lines 22–38.
- **Source Code**:
  ```dart
  Future<void> fetchAiInsights() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/admin/ai/business-health'));
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        setState(() {
          aiData = json['data'];
          isLoading = false;
        });
      }
    } catch (e) { ... }
  }
  ```
- **Defect**: The backend endpoint `/api/admin/ai/business-health` is protected by `admin: dict = Depends(get_admin)`, requiring a valid JWT with role `admin` or `super_admin`.
- **Failure Mode**: The Flutter app sends an unauthenticated HTTP GET with **no `Authorization` header**.
- **Impact**: The request is rejected by FastAPI with `401 Unauthorized` / `403 Forbidden`. The mobile screen perpetually displays:
  `"Failed to load insights. Check backend connection."`

---

## 4. Patient Confidentiality & Privilege Boundaries
- **Clinical Records**: E-prescriptions, session transcripts, and assessment responses are properly restricted to treating clinicians and authorized clinical admins.
- **Audit Logging**: Accessing safety events (`/api/admin/safety/events`) automatically records an audit log entry in `audit_logs` tracking the accessing admin's ID, role, and filter parameters for HIPAA / data-governance traceability.
