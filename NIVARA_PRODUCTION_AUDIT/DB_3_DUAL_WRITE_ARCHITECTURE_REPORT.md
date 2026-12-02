# NIVARA — PHASE DB-3: DUAL-WRITE ARCHITECTURE REPORT
**Platform:** NIVARA Mental Health & Teleconsultation Ecosystem  
**Repository Root:** `D:\mha\mha\`  
**Backend:** `mental_health_backend/`  
**Target:** Non-Blocking Shadow Dual-Write Architecture & Anti-Corruption Layer  
**Status:** IMPLEMENTED & VERIFIED  

---

## 1. Executive Summary

Phase DB-3 establishes the **Dual-Write Synchronization Subsystem** and the **Anti-Corruption Adapter Layer (ACL)** for the NIVARA platform. This allows user registrations, profile updates, and clinical professional credentials to be stored simultaneously in both MongoDB (authoritative primary) and PostgreSQL (shadow relational store).

### Key Architectural Invariants:
1. **Zero Downtime & Zero 500 Regressions**: MongoDB operations succeed independently. Any failure in PostgreSQL logging is caught and handled without failing caller transactions.
2. **Clinical Quarantine Enforcement**: All newly provisioned professionals in PostgreSQL default to `is_approved = FALSE` and `approval_status = 'PENDING'` until explicitly approved by an administrator.
3. **Integer Paise Conversion**: Consultation rates provided in decimal rupees are safely converted and persisted strictly in integer paise (`chat_rate_per_min_paise`, etc.).
4. **Anti-Corruption Layer (ACL)**: Guarantees 100% backward compatibility for all 5 client applications by emitting canonical legacy JSON payloads.

---

## 2. Dual-Write Lifecycle Flow

```mermaid
sequenceDiagram
    autonumber
    actor Client as Mobile / Web Client
    participant API as FastAPI Router
    participant Mongo as MongoDB (Authoritative Primary)
    participant Sync as DualWriteSyncManager
    participant PG as PostgreSQL (Shadow Relational)

    Client->>API: POST /api/patients or /api/create-doctor
    API->>Mongo: insert_one(document_data)
    Mongo-->>API: inserted_id (ObjectId)
    
    rect rgb(230, 245, 230)
        Note over API,PG: Non-Blocking Shadow Replication
        API->>Sync: sync_patient_creation() / sync_professional_creation()
        Sync->>PG: Begin AsyncSession
        Sync->>PG: Resolve/Create Role, User, Profile, Wallet, Professional, Rates
        Sync->>PG: Commit Transaction
        PG-->>Sync: User UUID / Professional UUID
    end

    API-->>Client: 201 Created (Canonical Legacy JSON Schema)
```

---

## 3. Subsystem Architecture

### 3.1 `DualWriteSyncManager` (`app/db/dual_write/sync_manager.py`)
- **Toggles**:
  - `DUAL_WRITE_ENABLED`: Configurable via environment variable (default: `true`).
  - `POSTGRES_AUTHORITATIVE`: Configurable via environment variable (default: `false`).
- **Synchronization Methods**:
  - `sync_patient_creation(patient_dict, mongo_id)`: Maps patient attributes to `users`, `user_profiles`, `user_roles`, and `wallets`.
  - `sync_professional_creation(prof_dict, mongo_id, role_type)`: Maps doctor/counselor attributes to `users`, `user_profiles`, `professionals`, and `professional_rates`.
  - `sync_professional_approval(custom_id, is_approved, status, admin_custom_id)`: Synchronizes admin approval actions, lifting or enforcing clinical quarantine.
  - `sync_professional_live_status(custom_id, live_status)`: Mirrors real-time online/offline status.

### 3.2 Anti-Corruption Adapter Layer (`app/db/adapters/serializer.py`)
Provides deterministic serialization between PostgreSQL relational models and legacy JSON shapes:
- **`serialize_user_for_client(user, profile, role)`**:
  - Emits `_id` (preserves MongoDB ObjectId or UUID), `userId` (`MHA-P...`), `patientId`, `doctorId`, `counselorId`.
  - Formats date of birth as `DD/MM/YYYY`.
- **`serialize_professional_for_client(prof, user, profile, rates)`**:
  - Emits `doctorId`, `name`, `rating`, `totalReviews`, `isApproved`, `liveStatus`.
  - Translates integer paise rates into decimal rupees (`chatRatePerMin`, `voiceRatePerMin`, `videoRatePerMin`, `slotAppointmentFee`).

---

## 4. Verification Evidence

- `test_04_dual_write_patient_synchronization`: PASSED
- `test_05_dual_write_professional_synchronization`: PASSED
- `test_06_acl_serializer_preserves_legacy_contracts`: PASSED
- `test_08_dual_write_fault_tolerance`: PASSED

Dual-write operates seamlessly, ensuring data consistency across datastores while isolating client traffic from transient database anomalies.
