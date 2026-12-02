# NIVARA — PHASE DB-3: ETL PIPELINE & RECONCILIATION REPORT
**Platform:** NIVARA Mental Health & Teleconsultation Ecosystem  
**Repository Root:** `D:\mha\mha\`  
**Backend:** `mental_health_backend/`  
**Target:** Historical Identity & Professional Data Extraction, Transformation & Loading  
**Status:** IMPLEMENTED & VERIFIED  

---

## 1. Executive Summary

Phase DB-3 implements an automated, idempotent ETL (Extract, Transform, Load) pipeline (`app/db/etl/mongo_to_postgres.py`) to migrate historical records from MongoDB collections to PostgreSQL with legacy ID mapping and automated parity validation.

---

## 2. Pipeline Architecture

```mermaid
flowchart TD
    subgraph MongoDB["MongoDB Collections"]
        M1[patients]
        M2[psychiatrists]
        M3[counselors]
        M4[mentors]
        M5[business_coaches]
        M6[buddies]
    end

    subgraph ETL["ETL Transformer (app/db/etl/mongo_to_postgres.py)"]
        T1["Extract & Deduplicate (by email / custom_id / _id)"]
        T2["Date Normalization (DD/MM/YYYY, ISO, datetime)"]
        T3["Rate Conversion (Rupees -> Integer Paise)"]
        T4["ID Bridge (ObjectId hex -> legacy_mongo_id)"]
    end

    subgraph PostgreSQL["PostgreSQL Relational Schema"]
        P1[(users)]
        P2[(user_profiles)]
        P3[(roles & user_roles)]
        P4[(wallets)]
        P5[(professionals)]
        P6[(professional_rates)]
    end

    M1 & M2 & M3 & M4 & M5 & M6 --> T1
    T1 --> T2 --> T3 --> T4
    T4 --> P1 & P2 & P3 & P4 & P5 & P6
```

---

## 3. Data Transformation Specifications

### 3.1 Patient Records
- **Source**: `patient_collection`
- **Identifier Preservation**: `_id` is stringified into `users.legacy_mongo_id`. `patientId` is stored in `users.custom_id`.
- **Date Handling**: Formats like `DD/MM/YYYY`, `YYYY-MM-DD`, and BSON `ISODate` are normalized to PostgreSQL `DATE`.
- **Initial Wallet**: A companion `Wallet` record is initialized with initial balance mapped from `walletBalance` in integer paise.

### 3.2 Professional Records
- **Source**: `psychiatrist_collection`, `counselor_collection`, `mentor_collection`, `business_coach_collection`, `buddy_collection`.
- **Clinical Governance**: `is_approved` and `approval_status` are preserved from the source document.
- **Rates**: `chatRatePerMin` ($₹$) is multiplied by 100 to yield `chat_rate_per_min_paise` ($p$).

---

## 4. Idempotency & Parity Verification

The pipeline incorporates automated parity checks comparing:
$$\text{Total Mongo Extracted} \le \text{PostgreSQL Total Users}$$

### Verification Results (`test_07_etl_pipeline_idempotency_and_parity`):
- **First Run**:
  - Patients: Extracted 2, Inserted 2, Skipped 0
  - Psychiatrists: Extracted 1, Inserted 1, Skipped 0
  - Parity Matched: **TRUE**
- **Second Run (Idempotency Test)**:
  - Patients: Extracted 2, Inserted 0, Skipped 2
  - Psychiatrists: Extracted 1, Inserted 0, Skipped 1
  - Parity Matched: **TRUE**
  - **Duplicate Records Created: ZERO (0)**

---

## 5. Standalone Execution Command

The pipeline can be invoked programmatically or executed as a standalone CLI script:
```powershell
cd D:\mha\mha\mental_health_backend
$env:PYTHONPATH="."
python -m app.db.etl.mongo_to_postgres
```
