# 03 — Backend Architecture, Financial & Real-Time Technical Audit

**Target**: `D:\mha\mha\mental_health_backend\`  
**Framework**: FastAPI 0.116.1, Uvicorn, Motor 3.5.1, Redis 5.x, Python-SocketIO 5.13  
**Auditor**: Independent Principal Systems & Security Auditor  
**Date**: November 2026  

---

## 1. Application Architecture & Initialization

### 1.1. Middleware Execution Order & Configuration
In `app/main.py`, middlewares are mounted in the following sequence:
1. `TenantMiddleware`: Extracts tenant ID from headers or subdomains for multi-tenant SaaS readiness.
2. `CORSMiddleware`: Configured to read `ALLOWED_ORIGINS` from environment with localhost fallbacks for non-production environments (`allow_origin_regex` for localhost ports).
3. `SessionMiddleware`: Protects Starlette session state. Enforces a strict startup check raising a `RuntimeError` if `SESSION_SECRET` is unset.
4. `SlowAPIMiddleware`: Intercepts requests for sliding-window rate limiting.
5. `logging_middleware`: Structured HTTP logging recording method, URL, status code, latency, and client IP.

### 1.2. Database & Background Lifecycle
On startup (`@app.on_event("startup")` in `main.py` lines 230–257):
- Verifies MongoDB connectivity via `db.list_collection_names()`.
- Initializes Firebase Admin SDK (`init_firebase()`).
- Launches asynchronous background workers:
  - `process_notifications()`: Consumes queued notifications.
  - `ping_loop()`: Heartbeat monitor for live consultations.
- Invokes `create_indexes()` to ensure compound and unique indexes on MongoDB collections.

---

## 2. Authentication & Authorization Mechanics

### 2.1. Password Security
- **Hashing Algorithm**: Bcrypt via Passlib (`pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")`) in `app/utils/constants.py`.
- **Truncation Boundary**: Truncates passwords to 72 bytes before hashing and verification (`password[:72]`), preventing denial-of-service via computationally excessive bcrypt input.
- **Verification**: Strict timing-safe verification with fallback to raw `bcrypt.checkpw`.

### 2.2. Token Architecture (JWE Encrypted Tokens)
- **Encryption Algorithm**: Compact JWE (JSON Web Encryption) with direct symmetric key (`dir`) and encryption algorithm `A256CBC-HS512` in `app/utils/jwt_tokens.py`.
- **Secret Key Dependency**: Requires a 64-byte base64-decoded key (`JWE_SECRET_KEY`).
- **Token Lifecycles**:
  - Access Token: 15 minutes (`expires_minutes=15`).
  - Refresh Token: 30 days (`expires_days=30`).
- **Token Rotation & Revocation**:
  - `auth_guard.py` checks token expiration. If an access token has expired, it extracts `X-Refresh-Token` from headers.
  - It validates the refresh token payload against the stored `refreshToken` string in the user's database document.
  - If valid, a new access token is minted and attached to `request.state.new_access_token`.

### 2.3. Identity Fragmentation Risk
The backend maps user identities across **7 separate MongoDB collections**:
- `psychiatrists` (mapped to `RoleEnum.psychiatrist`)
- `counselors` (mapped to `RoleEnum.counselor`)
- `mentors` (mapped to `RoleEnum.mentor`)
- `business_coaches` (mapped to `RoleEnum.business_coach`)
- `buddies` (mapped to `RoleEnum.buddy`)
- `patients` (mapped to `RoleEnum.user` / patient)
- `admin` (mapped to `RoleEnum.admin` / superadmin)

In `auth_guard.py`, `get_current_user` constructs complex `$or` queries across ID alias keys:
```python
query_or = [
    {"userId": userId}, {"patientId": userId}, {"doctorId": userId},
    {"counselorId": userId}, {"psychiatristId": userId}, {"mentorId": userId}, {"buddyId": userId}
]
```
**Risk**: Lack of a single authoritative user table makes cross-role migrations, multi-role users (e.g., a psychiatrist who is also receiving counseling as a patient), and referential integrity difficult to maintain.

---

## 3. Financial & Wallet Architecture Audit

### 3.1. Single-Owner Wallet Service (`wallet_service.py`)
All financial mutations flow strictly through `app/services/wallet_service.py`.

#### Key Financial Components:
1. **Append-Only Ledger**:
   The authoritative balance is derived by aggregating the `wallet_transactions` collection:
   ```python
   pipeline = [
       {"$match": {"$or": [{"toUserId": {"$in": aliases}}, {"fromUserId": {"$in": aliases}}]}},
       {"$group": {
           "_id": None,
           "total_credits": {"$sum": {"$cond": [{"$in": ["$toUserId", aliases]}, "$amount", 0]}},
           "total_debits":  {"$sum": {"$cond": [{"$in": ["$fromUserId", aliases]}, "$amount", 0]}},
       }},
   ]
   ```
2. **Cached Snapshot**:
   The `wallet` collection stores a cached snapshot (`balance`, `updatedAt`) updated immediately after every confirmed ledger insert.
3. **Distributed Concurrency Lock (Redis)**:
   Debits and credits acquire a distributed Redis lock:
   `lock_key = f"wallet:{user_id}"` with a 10-second timeout and 5-second blocking timeout.
4. **Negative Balance Prevention**:
   Prior to inserting any debit, `current_balance` is computed; if `current_balance < abs(amount)`, a `ValueError("Insufficient wallet balance")` is raised and no transaction is recorded.

### 3.2. Razorpay Payment Hardening (`payment_hardened_routes.py`)
Tested via `tests/test_payment_hardening.py` (6/6 tests passing):
- **HMAC Signature Verification**: Validates `razorpay_signature` using HMAC-SHA256 against `RAZORPAY_KEY_SECRET`. Rejects forged signatures with HTTP 401.
- **Order & Amount Matching**: Compares received amount against the stored order amount in `razorpay_orders`. Rejects mismatches with HTTP 400.
- **Idempotency & Replay Protection**: `payments` collection enforces a unique index on `razorpay_payment_id` and `idempotency_key`. Duplicate payment webhooks or duplicate callback submissions return the existing confirmation without double-crediting funds.
- **Atomic MongoDB Transactions**: Payment capture and wallet credit are wrapped in an asynchronous MongoDB multi-document transaction (`client.start_session()`).

---

## 4. Consultation Lifecycle & Reverse Billing Engine

### 4.1. Lifecycle State Machine
Consultations in `live_session_routes.py` transition through strict states:
```
[User Request] 
      │
      ▼
   QUEUED ──(if expert busy)──┐
      │                       │
      ▼                       ▼
  INITIATED ──────────► WAITING_FOR_EXPERT
      │                       │
      ▼                       ▼
  ACCEPTED ───────────► CONNECTED (Active WebRTC / Chat)
      │
      ▼
   ENDING (Countdown expired or manual hangup)
      │
      ▼
  COMPLETED ──────────► SETTLED (Commission deducted, expert credited)
```

### 4.2. Astrotalk-Style Reverse Countdown Timer
Validated via `test_wallet_reverse_timer.py` (12/12 scenarios passing):
1. **Server-Authoritative Calculation**:
   Calculated dynamically via `calculate_session_tick()`:
   $$\text{affordableSeconds} = \left\lfloor \frac{\text{walletBalance}}{\text{ratePerMinute}} \times 60 \right\rfloor - \text{elapsedSeconds}$$
2. **Client Resistance**:
   Clients cannot forge time remaining. On every heartbeat ping (`/api/live_sessions/ping`), the server recalculates elapsed time from `billingStartedAt` stored in MongoDB and current wallet balance.
3. **Low-Balance Alerts**:
   - `warningLevel = "NORMAL"` (> 120s remaining)
   - `warningLevel = "LOW"` (60s to 120s remaining)
   - `warningLevel = "CRITICAL"` (< 60s remaining)
   - `warningLevel = "INSUFFICIENT_BALANCE"` (0s remaining -> server issues forced termination)
4. **Mid-Consultation Top-Up**:
   If a user recharges their wallet during a call, the next heartbeat detects the updated balance and extends `remainingAffordableSeconds` in real time without dropping the connection.

---

## 5. Real-Time Socket.IO & ZegoCloud Calling

### 5.1. Socket.IO Configuration (`chat_routes.py`)
- Mounted under `/socket.io`.
- Backed by Redis Manager for multi-node broadcast pub/sub.
- **Canonical Messaging**:
  - Client sends `client_message_id`, `text`, `session_id`, `receiver_id`.
  - Server sets authoritative `server_timestamp = datetime.utcnow().isoformat()` and generates unique `message_id = MSG-<uuid>`.
  - Messages are sorted strictly by `server_timestamp` ascending.
  - Delivery receipts (`delivered = True`, `delivered_at`) and read receipts (`read = True`, `read_at`) upgrade message states in real time.

### 5.2. ZegoCloud Telehealth Video/Audio Calling
- Configured via `app/utils/zego_utils.py` and `app/services/zego_socket.py`.
- Generates server-side tokens for WebRTC room admission based on `ZEGO_APP_ID` and `ZEGO_SERVER_SECRET`.
- Validates room membership and emits `call_invite`, `call_accepted`, `call_rejected`, and `call_ended` socket events.

---

## 6. Critical Defects & Vulnerabilities Discovered

### Finding B-01: Critical Async Await Omission in `alert_manager.py`
- **Location**: `app/utils/alert_manager.py`, lines 36, 38, 40, 46, 47.
- **Defect**: The Redis instance is an asynchronous client (`redis.asyncio`), but commands `redis.zadd()`, `redis.zremrangebyscore()`, `redis.zcard()`, `redis.exists()`, and `redis.setex()` are invoked **without `await`**.
- **Impact**: All sliding-window threshold counts fail silently; coroutines are never awaited (triggering Python `RuntimeWarning`), and production threshold alerts (e.g., 500 error spikes, payment failures) are **never triggered**.

### Finding B-02: Predictable Secrets in Committed `.env` File
- **Location**: `.env`, lines 8–11.
- **Defect**: `JWE_SECRET_KEY` and `FERNET_SECRET` decode to repetitive non-random strings (`0123456789012345...`). `SECRET_KEY` and `SESSION_SECRET` contain predictable text values.
- **Impact**: In a real production deployment, anyone possessing the predictable key can forge JWE authentication tokens for arbitrary patient, doctor, or administrator identities.

### Finding B-03: Placeholder Third-Party Credentials
- **Location**: `.env`, lines 21, 25–27, 30, 39.
- **Defect**: Contains `your-zego-server-secret`, `your-cloud-name`, `your-api-key`, `your-openai-key-here`.
- **Impact**: Image uploads to Cloudinary fail; ZegoCloud server token authentication will reject call handshakes unless real credentials are provided.
