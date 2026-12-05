# PHASE 11.5 — REGRESSION TEST REPORT

| Test Suite | Type | Command | Result | Scope / Limitations |
|---|---|---|---|---|
| **Backend Phase 11.5 Suite** | Unit + Mocked Endpoint | `python -m pytest tests/test_phase11_5_zego_and_session.py -v` | **11 passed, 0 failed in 8.62s** (exit `0`) | AES-CBC Token04 decryption + mocked async DB/Socket.IO |
| **Backend Full Suite** | Unit + Mocked Integration | `python -m pytest tests/ -q --tb=short` | **154 passed, 4 skipped, 6 warnings in 43.27s** (exit `0`) | 4 tests skipped without external `LIVE_POSTGRES_URL` |
| **Flutter Unit & Widget Suite** | Unit + Widget | `flutter test --no-pub` | **25 passed, 0 failed** (exit `0`) | Includes `phase11_5_zego_permissions_test.dart` (mocked permissions) |
| **Flutter Static Analysis** | Static Analyzer | `flutter analyze --no-pub --no-fatal-infos` | **0 errors** (144 pre-existing warnings/infos) | Verified in Phase 11.3/11.5 |
| **Real ZegoCloud SDK / Device** | Live Hardware / Network | — | **NOT EXECUTED** | No physical Android/iOS device attached |
