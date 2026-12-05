# 11 — End-to-End Business Workflow Results

**Audit Date:** 2026-12-05  
**Staging Environment:** `https://nivara-api.187.126.121.78.nip.io` (Hostinger VPS `187.126.121.78`)

---

## 1. Live Staging Probes Executed

| Probe | Result | Measured Latency | Notes |
|---|---|---:|---|
| `GET /health` | `HTTP 200` | 1610.2 ms | `mongo: healthy`, `redis: healthy`, `postgres: healthy`, `cutover_mode: SHADOW_DUAL_WRITE` |
| `GET /api/doctors?limit=5` | `HTTP 200` | 580.5 ms | Empty list (fresh staging DB) |
| `GET /api/counselors?limit=5` | `HTTP 200` | 330.2 ms | Empty list (fresh staging DB) |
| `GET /api/admin/metrics/overview` (unauth) | `HTTP 401` | 529.0 ms | Auth guard enforced |
| `GET /api/founder-os/metrics` (unauth) | `HTTP 401` | 294.8 ms | Auth guard enforced |
| `POST /api/login` (`email` field) | `HTTP 400` | — | Rejects `email` field; requires `username` field |
| `POST /api/login` (`username`, `role=admin`) | `HTTP 200` | — | Returns `accessToken`, `refreshToken`, `userId`, `role` |
| `GET /api/admin/metrics/overview` (auth) | `HTTP 200` | — | 870 bytes |
| `GET /api/admin/audit-logs` (auth) | `HTTP 200` | — | 71 bytes |
| `GET /api/founder-os/metrics` (auth) | `HTTP 200` | — | 127 bytes |
| `GET /api/admin/professionals/psychiatrist` (auth) | `HTTP 200` | — | 71 bytes |
| `GET /api/admin/users` (auth) | `HTTP 200` | — | 81 bytes |
| `GET https://nivara.187.126.121.78.nip.io/` | `HTTP 200` | 646.5 ms | 114,637 bytes |
| `GET https://nivara.187.126.121.78.nip.io/experts` | `HTTP 200` | 487.3 ms | 31,850 bytes |
| `GET https://nivara-admin.187.126.121.78.nip.io/` | `HTTP 200` | 1699.3 ms | 462 bytes |

---

## 2. Six-Workflow Verification Status

1. **Workflow 1 — Patient Journey:** **Partial / Blocked on Device & Audio.** Backend + Flutter code exist for registration, login, discovery, booking, Razorpay checkout, and Socket.IO chat; **blocked** on physical device E2E, Zego audio/video (unimplemented in Flutter `lib/`), and onboarding Step 2 data loss (`patient_register_screen.dart`).
2. **Workflow 2 — Professional Journey:** **Partial / Blocked.** Admin approval works on backend/Admin UI, `ExpertDashboardScreen` & `ProviderEarningsScreen` exist; **blocked** by `SplashScreen` routing non-patients to `AppRouter.admin`, simulated KYC in `professional_register_screen.dart`, and placeholder `ProviderScheduleScreen`/`ProviderClientsScreen`.
3. **Workflow 3 — Financial Journey:** **Automated-Tested (Mock/Local PG), Not Staging E2E Verified + Critical Bugs Found.** 125 backend tests pass locally, but live Razorpay sandbox keys are not provisioned in staging `.env` and critical code bugs exist in `wallet_hold_routes.py`, `settlement_routes.py`, `payment_hardened_routes.py`, and `ping_engine.py`.
4. **Workflow 4 — Admin Journey:** **Verified on Staging API + UI Build.** Admin login, metrics, audit logs, users, and professionals endpoints return `200 OK` on staging. `RoleManagement`, `BroadcastCenter`, `ContentHub`, and 3 pagination controls remain incomplete.
5. **Workflow 5 — Founder Journey:** **Backend Verified, Mobile App Blocked.** `/api/founder-os/metrics` returns `200 OK` on staging, but `mental_health_founder_app` does not call it and uses in-memory-only token storage.
6. **Workflow 6 — Website Journey:** **Verified Live (`200 OK`) for `/` and `/experts`, Broken Downstream.** Clicking live experts to `/experts/[id]` 404s; `/contact` form has no `onSubmit`; 7 footer/palette links 404.
