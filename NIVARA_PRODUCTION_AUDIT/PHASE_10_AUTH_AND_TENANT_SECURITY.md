# Phase 10 — Auth, Debug Endpoints & Tenant Security (Stages 6 & 7)

**Files Modified:**
- `mental_health_backend/app/services/google_route.py`
- `mental_health_backend/app/services/wallet_routes.py`
- `mental_health_backend/app/services/ai_consultation_routes.py`
- `mental_health_backend/app/utils/auth_guard.py`
- `mental_health_backend/app/utils/tenant_middleware.py`

## Changes Implemented

1. **Debug & Profile Endpoints Locked Down (Stage 6):**
   - `DELETE /api/auth/google/debug/clear_states` (`google_route.py`): Requires `get_current_user` + `admin` role and returns `403` in `staging`/`production`.
   - `PUT/POST /api/patient/complete-profile/{user_id}` (`google_route.py`): Requires `get_current_user` and verifies caller owns `user_id` (or `admin`).
   - `GET /api/wallet/call` (`wallet_routes.py`): Requires `get_current_user` and verifies caller is a call participant or `admin`.
   - `GET /api/ai/consultation/summary/{session_id}` (`ai_consultation_routes.py`): Requires `get_current_user` and verifies caller is `userId`, `expertId`, or `admin`.
2. **Session Revocation, Refresh Expiry & Tenant Isolation (Stage 7):**
   - `auth_guard.py:get_current_user`: Enforces refresh token `exp` check (`401` if expired) and rejects revoked/missing active sessions (`if not active_session: raise HTTPException(401, ...)`).
   - `tenant_middleware.py` + `auth_guard.py`: `TenantMiddleware` initializes `current_tenant_id` to `None` (never trusts unverified `X-Tenant-ID` headers); `auth_guard.py` binds `current_tenant_id` from trusted `db_user`/`payload` and rejects cross-tenant `X-Tenant-ID` spoofing with `403`.

## Verification
- `test_debug_profile_call_summary_require_auth_and_ownership`: **PASSED**
- `test_auth_guard_rejects_revoked_session_and_spoofed_tenant`: **PASSED**
