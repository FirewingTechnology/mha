# 04 — Admin Web Complete Code Audit (`mental_health_admin/`)

**Audit Date:** 2026-12-05  
**Scope:** `D:\mha\mha\mental_health_admin\` (30 page files, 3 component files, Axios/Socket.IO layer)

---

## 1. Automated Checks

- `npm run lint` (`eslint .`): **0 errors, 0 warnings** (`exit 0`).
- `npm run build` (`vite build`): **Passed** in `3.72s` (`exit 0`); main JS bundle `2,151.09 kB` (`663.69 kB` gzip — Vite chunk > 500 kB warning).
- **Unit / Component / E2E Tests:** **0 test files exist.**

---

## 2. Auth, Routing & RBAC (`src/App.jsx`, `src/api/axios.js`, `src/components/Sidebar.jsx`)

- **[High] No Client RBAC Enforcement:** `App.jsx:56` only checks `!!localStorage.getItem('adminToken')`. Any logged-in admin sees all routes (`FounderOS`, `FounderAI`, `CommandCenter`, `RoleManagement`).
- **[Medium] No Token Refresh Flow:** `SignIn.jsx` stores `adminRefreshToken`, but `axios.js` never refreshes on `401` (immediately clears `adminToken` and redirects to `/login`), and `Sidebar.jsx` logout does not clear `adminRefreshToken` or call `/api/logout`.
- **[Medium] Orphaned / Unlinked Files:** `Patient360.jsx`, `professionals/ProfessionalList.jsx`, and `professionals/ProfessionalsManagement.jsx` are unrouted; `OperationalIntelligence.jsx` (`/ops-intelligence`) is routed in `App.jsx` but missing from `Sidebar.jsx`.
- **[Low] Global Search Unwired:** `Sidebar.jsx:124` has `// TODO: Implement global search dropdown logic fetching from /api/admin/search?q=`.

---

## 3. Page-by-Page Integration Status

### Live API / Socket-Backed (with noted gaps)
- `SignIn.jsx` (`POST /api/login`), `Dashboard.jsx` (`GET /api/admin/metrics/overview`), `Realtime.jsx` (Socket.IO), `LiveSessionMonitor.jsx` (`/live_sessions/active`, `force_end`, Socket.IO), `UserDirectory.jsx` (`/api/admin/users`, pagination UI), `User360.jsx` (`/api/admin/users/:id/360`), `ProfessionalsHub.jsx` (`/api/admin/professionals/:role`, approve, rates), `FinanceExplorer.jsx` (`/api/admin/operations/finance-overview`, `/transactions`, CSV export), `UserAnalytics.jsx`, `AppointmentIntelligence.jsx`, `ProfessionalPerformance.jsx`, `GeographicIntelligence.jsx`, `FounderAI.jsx`, `ComplianceExplorer.jsx`.
- **Pagination Bug (3 pages):** `RefundsManager.jsx`, `SafetyCenter.jsx`, and `AuditLogsViewer.jsx` hold `page` state and pass it to the API, but render **no pagination UI controls** and no `isError` UI.

### Mock / Static / Partially Wired Pages
- `RoleManagement.jsx`: **100% static/mock** (`roles` array at L5–11; `Add Admin` and `Manage` buttons have no `onClick`).
- `BroadcastCenter.jsx`: Fetches campaigns, but `Create Broadcast` form & `Send Now` / `New Broadcast` buttons (L24–57) have no state bindings or `POST` call.
- `ContentHub.jsx`: Fetches blogs, but `Total Views` (`12,450`), `Resources` (`24`), `Assessments` (`8`) are hardcoded; `Create New` and `Edit` buttons have no `onClick`.
- `TicketDashboard.jsx`: Fetches tickets, but `Avg Resolution` (`4.2 hrs`) and `Resolved (30d)` (`142`) are hardcoded; row `cursor-pointer` has no `onClick`.
- `MedicalOpsCenter.jsx`: Socket-backed, but `stats` (`{ today: 45, missed: 2, cancelled: 4 }`, L10) and `adminId: 'founder'` (L15) are hardcoded.
- `FounderOS.jsx`: Fetches `/api/founder-os/metrics` + Socket.IO, but `revenueHistory` (L33–40) and `KPICard` trends (L102–105) are hardcoded.
- `RevenueAnalytics.jsx`: Hardcoded `Failed Payments: 0%` (L95).
- `EmotionalIntelligence.jsx`: Hardcoded `avgWellness` fallback `76.4` (L35) and `Safety Scan Coverage: 100%` (L91).
- `CommandCenter.jsx`: `Send to Inactive Segment` button (L140) has no `onClick`.
- `OperationalIntelligence.jsx`: Hardcoded `Inactive Professionals: 0` (L47) and unwired `Send Promo` button (L97).
- `FraudEngine.jsx`: `Recent Anomalies` card (L111–121) is hardcoded static empty state; `handleEvaluate` swallows errors to `console.error`.
