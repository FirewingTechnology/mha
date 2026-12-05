# PHASE 11.2 — BACKEND API INVENTORY

**Source**: Direct FastAPI OpenAPI & router introspection on `mental_health_backend/app/main.py` (`82` `include_router` registrations + `1` Socket.IO ASGI mount at `/socket.io`).
**Total OpenAPI REST Operations**: **262** (`205 AUTH`, `57 PUBLIC`) + **1** `/socket.io` real-time mount.

## 1. Endpoint Distribution by Module / Tag

| Router / Tag | Ops | Auth | Flutter Integration Status | Test Coverage |
|---|---|---|---|---|
| `Auth` (`login_routes`, `register_routes`, `auth_routes`, `google_route`, `reset_password_user`) | 19 | Mixed | **Integrated** (`login`, `register`, `otp/*`, `google`, `logout`, `token/refresh`, `user/profile`) | `pytest` unit + Phase 10 auth tests |
| `Live Sessions` (`live_session_routes.py`) | 17 | `AUTH` | **Integrated** (`/request`, `/request_status/:id`, `/connected`, `/ping`, `/end`, `/my-session`, `/pending_for_expert`, `/accept`, `/reject`, `/set_status`) | Phase 11 P1 85/15 test + session tests |
| `Wallet System` (`wallet_routes.py`) & `Wallet Hold Engine` (`wallet_hold_routes.py`) | 9 | `AUTH` | **Partially Integrated** (`/wallet/balance`, `/wallet/transaction_history` used; `/wallet/holds/*` unused & missing `/api` prefix) | Phase 10 P0 wallet & hold tests |
| `Payments Hardened` (`payment_hardened_routes.py`) | 7 | `AUTH` / Webhook HMAC | **Integrated (with contract gap)** (`/payments/wallet/create-order`, `/payments/wallet/verify-callback` — Flutter omits `idempotency_key`) | Phase 10 P0 Razorpay tests |
| `Settlement Engine` (`settlement_routes.py`) | 3 | `AUTH` | **Not Integrated** (Flutter `Withdraw` button is a fake SnackBar) | Phase 10 P0 settlement test |
| `Appointments` (`appointment_routes.py`) & `Appointment Requests` (`appointment_request_routes.py`) | 11 | `AUTH` | **Broken / Unused** (legacy `AppointmentService` mismatches schema/method/roles; Riverpod uses live sessions only) | Phase 10/11 P0/P1 tests |
| `Psychiatrist` / `Counselors` / `professionals` / `Departments` | 20 | Mixed | **Partially Integrated** (`/professionals/discover` active; `/doctors`, `/counselors` in broken filter screen; double `/api/api/` bug in `AppointmentService`) | Existing unit tests |
| `Chat` (`chat_routes.py`) & `/socket.io` | 3 + WS | `AUTH` (permissive on WS) | **Integrated** (`/chat/rooms`, `/chat/history`, Socket.IO events) | Partial unit tests |
| `Assessment` (`assesment_routes.py`) | 8 | `AUTH` | **Not Integrated in reachable UI** (`AssessmentsScreen` is local-only; `AssessmentService` uses wrong `/assessment/*` paths) | Unit tests |
| `Prescriptions` (`prescription_routes.py`) & `Medicines` (`medicine_route.py`) | 6 | `AUTH` | **Broken / Unused** (`PrescriptionService` uses wrong paths & schemas) | Phase 11 approval test |
| `Admin *` (`Control Center`, `Analytics v2`, `Operations v2`, `CMS`, `Support`, `Compliance`, `Broadcast`, `Fraud`, `Warehouse`, `Founder`, `CEO`, `RBAC`, etc.) | ~65 | `AUTH` (Admin/Founder) | **N/A for Flutter** (used by `mental_health_admin/` & `mental_health_founder_app/`) | Admin/Backend tests |
| `AI *` (`AI Journal`, `AI Expert Matcher`, `Emotion Engine`, `Digital Twin`, `Recovery Coach`, `Self Healing`, `Wellness Feed`, `Therapist Workspace`, `Family Mode`, `Emotion Music`, `Crisis Risk`, `AI Consultation`, `Self Talk`) | ~35 | `AUTH` | **Not Integrated** (Flutter screens for these are hardcoded/mocked) | Minimal / none |
| `ZegoMeet` (`googlemeet_routes.py`), `Calls` (`video_call_history_routes.py`), `Reviews`, `Availability`, `Earnings`, `TODO`, `Wellness`, `Notifications` | ~39 | `AUTH` | **Unused / Mismatched** (`call_service.dart` hits nonexistent `/call/initiate`; `ProviderScheduleScreen` is stub) | Phase 11 ZegoMeet approval test |

## 2. Duplicate Operation IDs Observed in FastAPI OpenAPI
FastAPI emitted 3 `Duplicate Operation ID` warnings during `app.openapi()`:
1. `save_user_assessment_api_user_assessments_post` (`app/services/assesment_routes.py`)
2. `create_room_api_rooms__post` (`app/services/room_routes.py`)
3. `change_password_api_change_password_post` (`app/services/reset_password_user.py`)

*(Full 262-row OpenAPI route dump was generated from `app.main:app.openapi()` during audit verification.)*
