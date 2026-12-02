# 08 — Database, Data Models & Data Governance Audit

**Database Technology**: MongoDB (Motor Async Driver 3.5.1, PyMongo 4.8.0)  
**Database Name**: `mental_health`  
**Auditor**: Independent Principal Systems & Security Auditor  
**Date**: November 2026  

---

## 1. Executive Summary

NIVARA relies on MongoDB as its single authoritative persistent data store. While an earlier migration effort toward SQLite / SQLAlchemy was initiated (documented in `MIGRATION_COMPLETE_SUMMARY.txt`), the live codebase operates entirely on MongoDB.

The database schema supports over **40 distinct collections** spanning user management, clinical scheduling, teleconsultation sessions, wallet ledgers, AI telemetry, and compliance logging.

---

## 2. Collection Inventory & Domain Mapping

| Domain | Primary Collections | Description & Record Types |
| :--- | :--- | :--- |
| **User Identity** | `users`, `patients`, `psychiatrists`, `counselors`, `mentors`, `buddies`, `business_coaches`, `admin` | User profiles, medical credentials, specialization, phone/email, password hashes. |
| **Consultations** | `appointments`, `appointment_requests`, `live_sessions`, `queues`, `calls`, `chats`, `rooms` | Scheduled slots, active WebRTC rooms, real-time messaging, waiting room queues. |
| **FinTech & Ledger** | `wallet`, `wallet_transactions`, `wallet_holds`, `payments`, `razorpay_orders`, `settlements`, `refund_requests` | Append-only ledger, user balance snapshots, escrow holds, payment audit records. |
| **Clinical Records** | `prescriptions`, `medicines`, `user_assessments`, `assessments`, `review` | Diagnostic notes, prescribed medications, PHQ-9/GAD-7 clinical assessments. |
| **AI & Telemetry** | `emotional_memory`, `risk_logs`, `digital_twin`, `ai_journals`, `self_talk`, `recovery_timelines` | Crisis trigger detections, mood logs, digital twin state, LLM conversation logs. |
| **Governance & Ops** | `audit_logs`, `audit_events`, `fraud_alerts`, `fraud_rules`, `compliance_events`, `sessions`, `otps` | Administrative actions, multi-device sessions, login OTPs, fraud engine alerts. |

---

## 3. Indexing Architecture & Concurrency Safeguards

Index definitions are automated via `app/database/mongo_indexes.py` executed at application startup.

### 3.1. Verified Unique & Hardened Indexes
- **Appointments Scheduling**:
  - `unique_psychiatrist_slot`: Compound unique sparse index on `[("doctorId", 1), ("date", 1), ("startTime", 1)]`.
  - `unique_counselor_slot`: Compound unique sparse index on `[("counselorId", 1), ("date", 1), ("startTime", 1)]`.
  *Protects against double-booking identical calendar slots.*
- **FinTech & Payments**:
  - `unique_razorpay_payment_id`: Unique sparse index on `payments.razorpay_payment_id`.
  - `unique_idempotency_key`: Unique sparse index on `payments.idempotency_key`.
  - `unique_razorpay_order_id`: Unique sparse index on `razorpay_orders.razorpay_order_id`.
  - `unique_refund_id`: Unique sparse index on `refund_requests.refund_id`.
  *Guarantees payment callback idempotency and prevents duplicate wallet top-ups.*
- **User Authentication**:
  - Unique sparse indexes on `users.email` and `users.mobile`.

### 3.2. Identified Indexing Gaps
1. **`wallet_transactions` Timestamp Querying**:
   While `wallet_transactions` has compound indexes on `(toUserId, timestamp)` and `(fromUserId, timestamp)`, transactions queried by `type` or filtered by administrative finance ranges lack a composite `[("type", 1), ("timestamp", -1)]` index.
2. **`risk_logs` Crisis Escalation Queries**:
   The admin safety center frequently filters by `[("risk_level", 1), ("status", 1), ("timestamp", -1)]`. A dedicated compound index should be added to prevent full collection scans as crisis logs accumulate.

---

## 4. Ledger Integrity & Consistency Audit

### 4.1. Double-Entry vs. Single-Ledger Balance
- Authoritative user balance is derived dynamically by summing credits and subtracting debits from `wallet_transactions`:
  $$\text{Balance} = \sum \text{Credits} - \sum \text{Debits}$$
- The `wallet` collection acts as a read cache. In `wallet_service.py`, every balance modification:
  1. Acquires a Redis distributed lock.
  2. Inserts an immutable transaction document into `wallet_transactions`.
  3. Re-aggregates the ledger.
  4. Updates the cached `wallet.balance` field.
  5. Releases the Redis lock.
- *Audit Finding*: This design is resilient against balance drift. Even if the cached snapshot in `wallet` becomes desynchronized due to a crash, the next ledger re-aggregation automatically heals the cached value.

### 4.2. Integer Paise vs. Float Representation
- In `default_pricing.py` and `wallet_service.py`, calculations are stored as standard `float` (e.g., `20.0`, `150.0`) in INR.
- *Recommendation*: While standard precision errors have not caused drift due to explicit `round(val, 2)` calls, enterprise FinTech systems should transition to **integer paise** (where ₹150.00 is represented as `15000` paise) to prevent floating-point rounding anomalies during high-volume micro-transactions.

---

## 5. Status of the SQLite Migration Branch

The repository contains several files related to an SQLite / SQLAlchemy migration:
- `app/database/database.py` (SQLAlchemy engine & session)
- `app/models/sqlite_models.py` (25+ ORM models)
- `app/services/login_routes_sqlite.py`
- `migrate_to_sqlite.py`
- `MIGRATION_COMPLETE_SUMMARY.txt`

### Audit Evaluation:
1. **Inactive in Production**: None of these files are imported or mounted in `app/main.py`.
2. **Architectural Mismatch**: Migrating a high-concurrency real-time teleconsultation and chat system to SQLite introduces database-level write locking (`database is locked` errors during concurrent consultations).
3. **Recommendation**: Formally deprecate and archive the SQLite files into a `/legacy_experiments/` folder to eliminate developer confusion.

---

## 6. Data Governance, Retention & Backup Readiness

1. **Automated Backups**: Shell scripts exist in `mental_health_backend/scripts/`:
   - `backup_mongo.sh`: Executes `mongodump` with gzip compression and timestamps.
   - `restore_mongo.sh`: Executes `mongorestore --drop`.
   *Gap*: Scripts are not scheduled via cron or integrated into cloud backup pipelines (e.g., AWS S3 automated rotation).
2. **Statutory Retention Rules**:
   - Clinical prescriptions and consultation records must be retained for at least **3 years** under the Indian Medical Council Act.
   - Financial transaction ledgers must be retained for **7 years** under Indian Income Tax / Companies Act regulations.
   - Hard deletions (`delete_one` / `delete_many`) should be strictly prevented on clinical and financial collections; soft deletes (`isDeleted: true`) must be enforced.
