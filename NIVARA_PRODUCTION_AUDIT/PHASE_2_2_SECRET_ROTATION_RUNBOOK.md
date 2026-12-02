# NIVARA — PRODUCTION SECRET ROTATION RUNBOOK
**Document Version:** 1.0.0  
**Phase:** 2.2 — Security & Deployment Hardening  
**Target Platform:** Render Cloud / MongoDB Atlas / Upstash Redis  
**Security Classification:** RESTRICTED — OPERATIONAL SECURITY  

---

## 1. PURPOSE & SCOPE

This runbook provides the authoritative, step-by-step operational procedure for rotating all critical production secrets, cryptographic keys, and third-party API credentials within the NIVARA platform.

### Scope of Managed Credentials
1. `GROQ_API_KEY` — AI Companion & Clinical Sentiment Inference Engine
2. `RAZORPAY_KEY_SECRET` — Payment Gateway Signature Verification & Order Verification
3. `RAZORPAY_WEBHOOK_SECRET` — Payment Webhook Raw Body HMAC SHA256 Signature Verification
4. `ZEGO_SERVER_SECRET` — Teleconsultation (Audio/Video/Streaming) Token Generation
5. `SECRET_KEY` & `SESSION_SECRET` — Application HMAC Tokens & Session Cookies
6. `JWE_SECRET_KEY` — RFC 7518 A256CBC-HS512 Authenticated Encryption (64 raw bytes)
7. `FERNET_SECRET` — Cryptographic Session Storage Symmetric Encryption (32-byte url-safe Base64)

---

## 2. PRODUCTION CREDENTIAL INVENTORY & IMPACT MATRIX

| Secret Key Name | Service Scope | Storage Location | Service Restart Required? | User Session Impact | Database Impact | Zero-Downtime Possible? |
|---|---|---|---|---|---|---|
| `GROQ_API_KEY` | Backend AI Services | Render Environment Variables | Yes (Auto-deploy) | None | None | Yes |
| `RAZORPAY_KEY_SECRET` | Backend Payment Gateway | Render Environment Variables | Yes (Auto-deploy) | In-flight checkouts only | None | Yes (Dual-key during grace period in Razorpay dashboard) |
| `RAZORPAY_WEBHOOK_SECRET` | Backend Webhook Receiver | Render Environment Variables | Yes (Auto-deploy) | In-flight webhooks during rollout | None | Yes |
| `ZEGO_SERVER_SECRET` | Backend Consultation RTC | Render Environment Variables | Yes (Auto-deploy) | Active calls unaffected; new token requests use new key | None | Yes |
| `SECRET_KEY` / `SESSION_SECRET` | Backend Core Authentication | Render Environment Variables | Yes (Auto-deploy) | Immediate invalidation of legacy HS256 tokens | None | No (Requires user re-login) |
| `JWE_SECRET_KEY` | Backend Secure Executive Tokens | Render Environment Variables | Yes (Auto-deploy) | Invalidation of active executive/founder JWE sessions | None | No (Requires executive re-login) |
| `FERNET_SECRET` | Backend Session Collection | Render Environment Variables | Yes (Auto-deploy) | **CRITICAL: Invalidation of all encrypted refresh tokens** | **Requires MultiFernet re-encryption script OR session flush** | No (Without migration script) |

---

## 3. DETAILED ROTATION PROCEDURES

---

### 3.1. `GROQ_API_KEY` Rotation

#### Purpose
Used by `app/services/ai_companion_service.py` to communicate with the Groq Cloud Llama-3/Mixtral inference API for user emotional companion chat, sentiment extraction, and crisis classification.

#### Step-by-Step Procedure
1. Log in to the **Groq Cloud Console** (`https://console.groq.com/keys`).
2. Click **Create API Key**, enter name `nivara-backend-prod-yyyy-mm-dd`.
3. Copy the newly generated key immediately.
4. Open the **Render Dashboard** -> Navigate to `mental-health-backend` -> **Environment**.
5. Update `GROQ_API_KEY` with the new value.
6. Click **Save Changes**. Render will automatically trigger a rolling deployment.
7. Monitor deployment logs for:
   ```
   ✅ Groq client initialized successfully with mixtral-8x7b-32768 model
   ```
8. **Verification**: Execute a test request to `/api/v1/ai/companion/chat` (or trigger an AI companion message in the Flutter app). Confirm status 200 and natural response generation.
9. **Retirement**: In the Groq Cloud Console, delete or deactivate the old API key.

#### Rollback
If the deployment logs report `Groq API Authentication Failure`:
1. Re-paste the previous key into Render Environment Variables.
2. Click **Save Changes**.

---

### 3.2. `RAZORPAY_KEY_SECRET` & `RAZORPAY_WEBHOOK_SECRET` Rotation

#### Purpose
- `RAZORPAY_KEY_SECRET`: Used in `app/services/payment_hardened_routes.py` to sign and verify client payment callbacks (`razorpay_signature`).
- `RAZORPAY_WEBHOOK_SECRET`: Used to verify server-to-server webhook raw request payload signatures using HMAC-SHA256.

#### Step-by-Step Procedure
1. Log in to the **Razorpay Dashboard** (`https://dashboard.razorpay.com/app/keys`).
2. Go to **Settings** -> **API Keys** -> Click **Regenerate Key**.
3. Select **"Deactivate old key in 24 hours"** (Grace Period) to ensure zero-downtime for in-flight patient transactions.
4. Copy the new `Key Id` and `Key Secret`.
5. Under **Settings** -> **Webhooks**, edit the active webhook URL (`https://mental-health-backend-5mt2.onrender.com/api/v1/payments/razorpay-webhook`).
6. Set a newly generated 32-character random webhook secret (`openssl rand -hex 16`).
7. Open **Render Dashboard** -> `mental-health-backend` -> **Environment**:
   - Set `RAZORPAY_KEY_ID` = New Key ID
   - Set `RAZORPAY_KEY_SECRET` = New Key Secret
   - Set `RAZORPAY_WEBHOOK_SECRET` = New Webhook Secret
8. Click **Save Changes** (triggers rolling reload).
9. **Verification**:
   - Perform a sandbox/live ₹1.00 wallet recharge via Flutter.
   - Send a test webhook from Razorpay Dashboard ("Test Webhook" button).
   - Check Render logs for:
     ```
     Webhook signature verified successfully. Event: payment.captured
     Payment ... already captured or successfully credited.
     ```
10. **Retirement**: After 24 hours, confirm old key deactivation in Razorpay.

#### Rollback
If signature verification fails on webhook callbacks:
1. Revert Render environment variables to previous secret values.
2. If old key was revoked prematurely, generate a fresh key pair in Razorpay and update Render immediately.

---

### 3.3. `ZEGO_SERVER_SECRET` Rotation

#### Purpose
Used in `app/services/zego_service.py` to generate cryptographically signed RTC consultation tokens for audio and video calls.

#### Step-by-Step Procedure
1. Log in to the **ZegoCloud Admin Console** (`https://console.zegocloud.com/`).
2. Navigate to **Project Management** -> Select **Nivara**.
3. Under **App Configuration**, locate **ServerSecret** and generate a secondary secret or rotate.
4. Copy the new 32-character hexadecimal ServerSecret.
5. In **Render Dashboard** -> `mental-health-backend` -> **Environment**:
   - Update `ZEGO_SERVER_SECRET` with the new value.
6. Click **Save Changes** (rolling deployment).
7. **Verification**:
   - In Flutter mobile app, initiate a test consultation room.
   - Verify room token generation passes without `ZegoTokenExpired` or `InvalidToken` error.
8. **Retirement**: Delete the old ServerSecret in the ZegoCloud console.

---

### 3.4. `SECRET_KEY` & `SESSION_SECRET` Rotation

#### Purpose
Used for general backend JWT signing and Starlette session cookies.

#### Step-by-Step Procedure
1. Generate a new high-entropy 64-byte random key:
   ```bash
   openssl rand -hex 64
   ```
2. Update `SECRET_KEY` and `SESSION_SECRET` in Render Environment Variables.
3. Save changes.
4. **Impact Notice**: All active patient and therapist web/mobile sessions will be invalidated. Users will be redirected to the login screen to re-authenticate.
5. **Verification**: Test login via `/api/v1/auth/login` and verify token validation passes.

---

### 3.5. `JWE_SECRET_KEY` Rotation

#### Purpose
Used by `app/utils/jwt_tokens.py` to encrypt and decrypt sensitive executive and founder access/refresh tokens using RFC 7518 `A256CBC-HS512`.

#### Key Constraints Enforced by Code
- Must decode to **exactly 64 raw bytes** (512 bits: 32 bytes AES-256 + 32 bytes HMAC SHA-512).
- Supported formats:
  - Canonical: 88-character Base64 (`openssl rand -base64 64`)
  - Hexadecimal: 128-character Hex (`openssl rand -hex 64`)
  - **64-character Hex is strictly REJECTED** (only 32 bytes).

#### Step-by-Step Procedure
1. Generate the canonical Base64 64-byte key:
   ```bash
   openssl rand -base64 64
   ```
2. Open Render Dashboard -> `mental-health-backend` -> **Environment**.
3. Update `JWE_SECRET_KEY`.
4. Click **Save Changes**.
5. During startup, `app/config/security_config.py` validates the raw byte length.
   - If valid: Backend boots cleanly.
   - If invalid: Backend raises `ValueError("JWE_SECRET_KEY must be exactly 64 bytes...")` and aborts boot, preventing corrupt state.
6. **Impact**: Founder/Executive tokens generated with the old JWE key will fail decryption with `InvalidTokenError`. The Flutter Founder App will intercept the 401 response and prompt the founder to log in again.
7. **Verification**: Log in to Founder App. Verify dashboard metrics load.

---

### 3.6. `FERNET_SECRET` Rotation

#### Purpose
Used to encrypt `refreshToken` strings at rest in MongoDB `sessions_collection`.

#### ⚠️ CRITICAL WARNING
`FERNET_SECRET` cannot simply be replaced in Render environment variables without preparation. Replacing this key without running the migration script will cause **all existing encrypted refresh tokens in MongoDB to fail decryption**, permanently breaking user refresh sessions.

See companion document: [PHASE_2_2_FERNET_MIGRATION_PLAN.md](file:///D:/mha/mha/NIVARA_PRODUCTION_AUDIT/PHASE_2_2_FERNET_MIGRATION_PLAN.md) for the automated `MultiFernet` re-encryption procedure.

---

## 4. EMERGENCY SECRET COMPROMISE PROTOCOL

If any secret is leaked publicly or accidentally committed to version control:
1. **Immediate Revocation**: Immediately revoke the key in the provider console (Groq, Razorpay, Zego).
2. **Deploy Replacement**: Generate a fresh key and apply it directly to Render Environment Variables.
3. **Audit Log Inspection**: Query MongoDB `audit_logs` and payment collections for suspicious transactions during the exposure window.
4. **Session Purge**: If `SECRET_KEY`, `JWE_SECRET_KEY`, or `FERNET_SECRET` is compromised, execute a full session invalidation in MongoDB:
   ```javascript
   db.sessions.updateMany({}, { $set: { isActive: false, revokedAt: new Date() } });
   ```
5. **Issue Security Advisory**: Document the incident in accordance with DISHA / ISO 27001 requirements.
