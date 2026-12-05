# 13 — Code Quality & Maintainability Audit

**Audit Date:** 2026-12-05

---

## 1. Key Maintainability Issues

1. **Duplicate & Overlapping Architectures in `mental_health_flutter`:**
   - Mixes `flutter_riverpod`, `provider`, and `get` (3 state libraries) and `dio` + `http` (2 HTTP clients), with parallel `lib/features/` vs `lib/screens/` + `lib/services/` + `lib/providers/` implementations (e.g. `AssessmentScreen` vs `AssessmentsScreen`, `PaymentsController` vs `PaymentService`).
   - 142 `flutter analyze` issues (unused imports, deprecated `withOpacity`, `avoid_print`, `use_build_context_synchronously`, `test_dio/test_swagger.dart`).
   - Root clutter: ad-hoc Python scripts (`apply_fixes.py`, `fix_api_service.py`, `delete_screens.py`), `analyze_*.txt`, `build_log.txt`.
2. **Duplicated Registrations & Dead Code in `mental_health_backend`:**
   - Duplicate router/middleware registrations in `app/main.py` (`reset_password_user`, `RateLimitExceeded`, duplicate imports L106–111).
   - Duplicate `get_admin_user` in `app/utils/dependencies.py:31-63`.
   - 4 unmounted routers in `app/services/` (`call_service_routes.py`, `login_history_routes.py`, `patient_review_route.py`, `status_routes.py`) and stray `video_call_test_payment.html`.
   - Missing `logger` import in `app/services/wallet_service.py:198,238`.
   - Commented-out route blocks in `appointment_routes.py:266-386, 762-788` and `# current_user` in `L842, L885`.
3. **ESLint Technical Debt in `nivara_web`:**
   - 146 lint problems (74 errors, 72 warnings): `react/no-unescaped-entities`, `react-hooks/set-state-in-effect`, unused imports, raw `<img>` tags.
4. **Orphaned Pages & Missing Error UI in `mental_health_admin`:**
   - `Patient360.jsx`, `ProfessionalList.jsx`, `ProfessionalsManagement.jsx` are unrouted; `/ops-intelligence` is omitted from `Sidebar.jsx`; `Sidebar.jsx:124` has an unimplemented search `TODO`.
5. **Analyzer Warnings in `mental_health_founder_app`:**
   - 6 `flutter analyze` info issues (`use_super_parameters`, `library_private_types_in_public_api`, `withOpacity`).
