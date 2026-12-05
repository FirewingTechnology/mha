# PHASE 11.5 — /MY-SESSION CONTRACT FIX

## 1. Fixes Implemented (`mental_health_backend/app/services/live_session_routes.py`)
Updated `GET /api/live_sessions/my-session` (`L296-339`):
- **Role Support**: Supports `user`, `patient`, `counselor`, `psychiatrist`, `doctor`, `mentor`, `business_coach`, `buddy`.
- **Status Coverage**: Queries `{"$or": [{"userId": user_id}, {"expertId": user_id}], "status": {"$in": ["initiated", "waiting_for_expert", "queued", "CONNECTING", "connecting", "ACTIVE", "active", "RECONNECTING", "reconnecting"]}}` sorted by `createdAt`, `startTime` descending.
- **Canonical Session ID Preservation**: Uses `session_id = doc.get("sessionId") or str(doc["_id"])` — never overwrites `SES-...` custom IDs with MongoDB `_id`.
- **Participant-Scoped Token**: Returns `zegoToken = zegoCallerToken` when `doc["userId"] == user_id`, `zegoCalleeToken` when `doc["expertId"] == user_id`, else `None`, alongside `mode`, `sessionType`, `expertName`, `userName`, `zegoAppId`, and `zegoJoinUrl`.

## 2. Verification
- `test_my_session_supports_all_statuses_and_preserves_session_id` (`CONNECTING`, `ACTIVE`, `RECONNECTING`, `initiated`, `active`, `reconnecting` + `SES-...` vs `ObjectId` fallback): **6/6 PASSED**.
