# PHASE 11.6 — SECURITY AND FINANCIAL RELEASE GATE

## 1. Financial & Database Authority
- **Database Authority**: `MONGODB_PRIMARY` preserved across all configurations.
- **Wallet Ledger & Holds**: Upfront holds (`debitedUpfront: True`) reconcile once via `commit_wallet_hold` / `release_wallet_hold`; integer-paise 85/15 split enforced across `ping_engine`, `earning` routes, and `live_session_routes`.
- **Razorpay Idempotency**: Flutter `PaymentsRepositoryImpl`, `PaymentsController`, and `WalletRepositoryImpl` all send `idempotency_key`; backend validates HMAC signatures, order ownership, atomic claim, and amount match.

## 2. Security & Hygiene Checks
- **Secrets**: `0` live secrets or signing keys in `git diff` or tracked files; hardcoded `admin@mentalhealth.app` bypass removed from `auth_service.dart`.
- **Socket.IO & Zego**: Unauthenticated Socket.IO `connect` rejected (`return False`); Zego Token04 (`04` + AES-CBC) tokens are strictly participant-scoped in `/accept`, `/request_status`, and `/my-session`.
- **CORS & Debug**: `ENVIRONMENT=production` (or `staging` with explicit `ALLOWED_ORIGINS` & `DEBUG=False`) restricts CORS origins and rejects sample crypto keys.
- **Pre-Production Caveats**:
  - Staging MUST use Razorpay test keys (`rzp_test_*`), isolated staging MongoDB/Redis, and non-production data.
  - Physical-device Zego/Razorpay SDK runtime and `nivara_web` legal draft sign-off (`/privacy`, `/terms`, `/refund`) remain pending before production.
