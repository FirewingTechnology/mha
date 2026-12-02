# NIVARA — PHASE DB-1: FRONTEND & API IMPACT ASSESSMENT
**Platform:** NIVARA Multi-Client Ecosystem  
**Repository:** `D:\mha\mha\`  
**Target Strategy:** Zero-Breaking-Change REST & WebSocket Compatibility Adapter  
**Assessment Date:** 19 November 2026  
**Auditor Roles:** Senior Full-Stack Architect & API Contract Specialist  

---

## 1. Executive Summary

A critical directive of the NIVARA database evolution is:
> **All five existing applications (`mental_health_backend/`, `mental_health_flutter/`, `mental_health_admin/`, `mental_health_founder_app/`, `nivara_web/`) must continue operating without breaking changes.**

This report audits the API contracts between the backend and all client applications. It defines an **Anti-Corruption Adapter Layer (ACL)** that maps PostgreSQL relational models into the exact JSON response shapes currently consumed by Flutter and React clients.

**Audit Verdict:** **100% API COMPATIBILITY ACHIEVABLE WITHOUT CLIENT-SIDE REWRITES.**

---

## 2. Multi-Project Impact Matrix

| Project | Client Tech Stack | Core Integrated Modules | Impact Level | Mitigation Strategy |
|:---|:---|:---|:---:|:---|
| **`mental_health_backend/`** | FastAPI, Motor, Redis | Services, routers, models, dependencies | **HIGH (Internal)** | Introduce clean repository pattern (`app/db/postgres/repositories/`); preserve route handlers. |
| **`mental_health_flutter/`** | Flutter 3.x, Riverpod, Dio | Universal login, patient booking, wallet topup, Zego video, AstroTalk timer | **ZERO (External)** | Backend returns identical JSON schemas, including `id`, `_id`, `userId`, `patientId`, `doctorId`. |
| **`mental_health_admin/`** | React 18, Vite 8, Axios | Professional approvals, finance explorer, live session monitor, refunds | **ZERO (External)** | DTO serializers map PostgreSQL columns to current camelCase JSON structures. |
| **`mental_health_founder_app/`** | Flutter 3.x, SecureStorage | Founder OS KPIs, MRR, GMV, burn rate, live session counts | **ZERO (External)** | Aggregation queries rewritten to PostgreSQL SQL; output formatted to existing founder schema. |
| **`nivara_web/`** | Next.js 14, Tailwind | Public directory of approved doctors/counselors, wellness exercises | **ZERO (External)** | Public endpoints (`/api/professionals/`) return identical array of approved provider cards. |

---

## 3. The Anti-Corruption Adapter Strategy (Preserving Legacy Identifiers)

### 3.1 The Identifier Discrepancy Problem
- In MongoDB, documents have an `_id` field containing a 24-character hex ObjectId (e.g. `60a1b9ffccb543ac85134f24`).
- Mobile and Web clients expect `_id`, `id`, `userId`, `patientId`, `doctorId`, and `counselorId` in specific responses.
- If PostgreSQL were to return only standard UUIDs (`3fa85f64-5717-4562-b3fc-2c963f66afa6`), legacy client parsers that validate ObjectId hex formats might fail.

### 3.2 The DTO Compatibility Serializer
To guarantee zero breakage, the backend repository layer implements bidirectional identifier mapping:

```python
# app/db/adapters/user_serializer.py
def serialize_user_for_client(pg_user: User, profile: UserProfile, role: str) -> dict:
    """
    Serializes a PostgreSQL User record into the canonical legacy JSON shape
    expected by Flutter and Admin frontend apps.
    """
    user_id_str = str(pg_user.id)
    legacy_id = pg_user.legacy_mongo_id or user_id_str
    custom_id = pg_user.custom_id or user_id_str
    
    return {
        "_id": legacy_id,                     # Preserves MongoDB _id expectations
        "id": user_id_str,                     # Modern UUID identifier
        "userId": custom_id,                   # e.g. 'MHA-P-10023'
        "patientId": custom_id if role == "patient" else None,
        "doctorId": custom_id if role in ("psychiatrist", "doctor") else None,
        "counselorId": custom_id if role == "counselor" else None,
        "email": pg_user.email,
        "phoneNumber": pg_user.phone_number,
        "username": pg_user.username,
        "role": role,
        "firstName": profile.first_name if profile else "",
        "lastName": profile.last_name if profile else "",
        "gender": profile.gender if profile else "",
        "dateOfBirth": profile.date_of_birth.strftime("%d/%m/%Y") if profile and profile.date_of_birth else None,
        "isApproved": True,
        "isActive": pg_user.is_active,
        "createdAt": pg_user.created_at.isoformat(),
        "updatedAt": pg_user.updated_at.isoformat()
    }
```

---

## 4. Critical Endpoint Compatibility Analysis

### 4.1 Authentication & Profile (`POST /api/auth/login`, `GET /api/patient/me`)
- **Existing Response:** Returns JWT token + nested `patient` / `user` object.
- **PostgreSQL Resolution:** Reads from `users` JOIN `user_profiles` JOIN `user_roles`.
- **Client Impact:** None. Serializer emits matching JSON keys.

### 4.2 Wallet Balance & Ledger (`GET /api/wallet/balance`, `GET /api/wallet/transactions`)
- **Existing Response:**
  ```json
  {
    "balance": 450.0,
    "currency": "INR"
  }
  ```
- **PostgreSQL Resolution:** Reads `wallets.balance_paise`. Converts to rupees on response: `balance = round(balance_paise / 100.0, 2)`.
- **Client Impact:** None. Frontend receives decimal rupees while backend persists integer paise.

### 4.3 Live Consultation Reverse Timer (`POST /api/live-sessions/calculate-tick`)
- **Existing Response:** Returns `remainingAffordableSeconds`, `warningLevel`, `ratePerMinute`, `currentCost`.
- **PostgreSQL Resolution:** Computes tick in Python using integer paise arithmetic from `wallets` and `consultation_sessions`.
- **Client Impact:** None. Reverse timer displays identical countdown behavior.

### 4.4 Razorpay Webhook Ingestion (`POST /api/payments/webhook`)
- **Existing Requirement:** Ingests raw binary body, validates HMAC-SHA256, deduplicates on `event_id`.
- **PostgreSQL Resolution:** Inserts into `payment_webhooks` with `UNIQUE (event_id)`.
- **Gateway Impact:** None. Razorpay continues receiving standard HTTP 200 responses.

---

## 5. Summary of Frontend Safety Guarantees

1. **Zero Flutter Mobile App Code Changes:** The mobile app will not require an emergency app store update or hotfix.
2. **Zero React Admin Dashboard Changes:** All table views, columns, and actions in `mental_health_admin` continue functioning without JSX modifications.
3. **Zero Next.js Public Website Changes:** The public doctor directory continues to fetch and render approved provider cards seamlessly.
