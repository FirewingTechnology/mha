# PHASE 11.3 — REGRESSION TEST REPORT

| Test Suite | Type | Command | Result | Notes / Limitations |
|---|---|---|---|---|
| **Backend Phase 11.3 Suite** | Mocked Integration & Unit | `python -m pytest tests/test_phase11_3_p0_p1_remediation.py -v` | **5 passed, 0 failed** in 12.53s (exit `0`) | Mocked async MongoDB & `TestClient` |
| **Backend Full Suite** | Unit + Mocked Integration | `python -m pytest tests/ -q --tb=short` | **143 passed, 4 skipped, 6 warnings** in 37.39s (exit `0`) | 4 tests skipped without external `LIVE_POSTGRES_URL` |
| **Flutter Unit & Widget Suite** | Unit & Widget | `flutter test --no-pub` | **22 passed, 0 failed** (exit `0`) | Includes `phase11_3_contracts_test.dart` |
| **Flutter Static Analysis** | Static Analyzer | `flutter analyze --no-pub --no-fatal-infos` | **0 errors** (144 pre-existing warnings/infos) | Exit `1` due to pre-existing warnings/infos |
| **Real Backend Integration (Staging)** | Live E2E | — | **NOT EXECUTED** | Prohibited from deploying to staging without approval |
| **Physical Android/iOS Device Tests** | Device Runtime | — | **NOT EXECUTED** | No physical device attached (Zego/Razorpay SDK UI unverified) |
