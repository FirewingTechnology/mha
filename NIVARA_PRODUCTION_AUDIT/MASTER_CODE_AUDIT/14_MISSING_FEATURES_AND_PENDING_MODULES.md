# 14 — Missing Features & Pending Modules

**Audit Date:** 2026-12-05

---

## 1. Completely Missing or Non-Functional Modules

1. **ZegoCloud Audio/Video Calling (`mental_health_flutter`):** `zego_uikit_prebuilt_call` is declared in `pubspec.yaml`, but 0 Zego imports or call UIs exist in `lib/`. `VideoCallScreen`, `AudioCallScreen`, and `ActiveConsultationScreen` media controls are stubs.
2. **Founder App Persistent Secure Storage, Role Guard & FounderOS Integration (`mental_health_founder_app`):** Uses in-memory map instead of `flutter_secure_storage`, lacks `founder` role validation, lacks `/api/founder-os/metrics` & Socket.IO wiring, and lacks `INTERNET` permission in main `AndroidManifest.xml`.
3. **Website Legal & Directory Pages (`nivara_web`):** `/privacy`, `/terms`, `/refund`, `/hospitals`, `/corporate`, `/faq` do not exist (404 from Footer/CommandPalette); `/experts/[id]` only resolves static mock experts; `/contact` has no `onSubmit`; 6 ComingSoon pages (`/case-studies`, `/communities`, `/courses`, `/mental-health`, `/partners`, `/research`); no `sitemap.ts` / `robots.ts` / `error.tsx`.
4. **Admin Role Management & Broadcast Sending (`mental_health_admin`):** `RoleManagement.jsx` is 100% static; `BroadcastCenter.jsx` create/send form is unwired; `ContentHub.jsx` create/edit buttons are unwired; global search in `Sidebar.jsx` is a `TODO`.
5. **Flutter Community, Mood, Wellness, Emergency SOS, Referrals, Rewards & Provider Schedule (`mental_health_flutter`):** Static/hardcoded placeholders with empty `onTap: () {}` handlers.
6. **Automated Frontend/Website Tests (`mental_health_admin`, `nivara_web`):** 0 test files in both web repositories.
7. **Clinical AI Summary & Crisis Escalation (`mental_health_backend`):** `ai_consultation_routes.py` returns hardcoded summary string; `crisis_risk_engine_routes.py` has no real-time escalation.
