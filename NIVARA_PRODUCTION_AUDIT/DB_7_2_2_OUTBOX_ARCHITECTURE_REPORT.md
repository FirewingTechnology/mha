# NIVARA — PHASE DB-7.2.2: OUTBOX ARCHITECTURE REPORT

**Repository:** `D:\mha\mha\`  
**Submodule:** `mental_health_backend`  
**Package:** `app/db/mongo_outbox/`  
**Branch:** `remediation/p0-blockers`  
**Base Commit:** `600a567e263e81c3e9445998ed6b46983530c5ca`  
**Audit Phase:** DB-7.2.2  

---

## 1. ARCHITECTURAL OVERVIEW

In NIVARA's operational model, MongoDB is the authoritative primary datastore. When transactions occur in MongoDB, synchronizing state to PostgreSQL (the target relational datastore) must never rely on fire-and-forget background tasks or un-persisted memory queues.

Phase DB-7.2.2 introduces the **MongoDB Transactional Outbox Pattern**, encapsulated in `app/db/mongo_outbox`:

```
+-----------------------------------------------------------------------------------+
|                           MONGODB PRIMARY DATASTORE                               |
|                                                                                   |
|   +--------------------------+             +----------------------------------+   |
|   |  Business Collection     |             |  Collection: mongo_outbox_events |   |
|   |  (users / appointments)  |             |                                  |   |
|   +------------+-------------+             +-----------------+----------------+   |
|                |                                             ^                    |
|                |  1. Atomic Session / Multi-Doc Tx Commit    |                    |
|                +---------------------------------------------+                    |
+-----------------------------------------------------------------------------------+
                                                               |
                                       2. Claim PENDING Events | (At-Least-Once)
                                                               v
                                             +----------------------------------+
                                             |        MongoOutboxWorker         |
                                             +-----------------+----------------+
                                                               |
                                3. ACID Transaction:           |
                                   - Idempotency check         |
                                   - Row-level lock (FOR UPDATE)
                                   - Credit/Debit ledger       |
                                   - Commit                    v
+-----------------------------------------------------------------------------------+
|                          POSTGRESQL SHADOW DATASTORE                              |
|                                                                                   |
|   +--------------------------+             +----------------------------------+   |
|   |         wallets          | <---------> |       wallet_transactions        |   |
|   +--------------------------+             +----------------------------------+   |
+-----------------------------------------------------------------------------------+
                                                               |
                               4. Acknowledge Status=PROCESSED | (Only after PG commit)
                                                               v
                                             +----------------------------------+
                                             | mongo_outbox_events (Updated)    |
                                             +----------------------------------+
```

---

## 2. COMPONENT DESIGN & SPECIFICATIONS

### 2.1 Collection Schema: `mongo_outbox_events`

Every event record stored in `mongo_outbox_events` strictly follows the schema:

```json
{
  "_id": "ObjectId(...)",
  "event_id": "c7a8b3d1-4e9f-4312-8d76-1a2b3c4d5e6f",
  "event_type": "wallet.credit",
  "aggregate_type": "wallet",
  "aggregate_id": "MHA-P-10023",
  "payload": {
    "user_id": "MHA-P-10023",
    "amount_paise": 50000,
    "reference_id": "topup_pay_12345",
    "transaction_type": "TOPUP",
    "reason": "Wallet top-up via UPI",
    "reasonForVisit": "[REDACTED_CLINICAL_DATA]",
    "notes": "[REDACTED_CLINICAL_DATA]"
  },
  "schema_version": 1,
  "status": "PENDING",
  "attempt_count": 0,
  "next_retry_at": null,
  "last_error": null,
  "idempotency_key": "topup_pay_12345",
  "correlation_id": "req-987654321",
  "created_at": "2026-11-23T23:55:00Z",
  "claimed_at": null,
  "processed_at": null
}
```

### 2.2 State Machine Transitions

```
          [ Mutation Enqueued ]
                    |
                    v
               +---------+
               | PENDING | <----------------------------+
               +----+----+                              |
                    |                                   | (Transient Failure /
                    | claim_event()                     |  next_retry_at expired)
                    v                                   |
              +------------+                            |
              | PROCESSING |                            |
              +-----+------+                            |
                    |                                   |
         +----------+----------+                        |
         |                     |                        |
(PG Commit Success)      (PG Commit Failure)            |
         |                     |                        |
         v                     v                        |
  +-----------+           +----------+                  |
  | PROCESSED |           |  FAILED  | -----------------+
  +-----------+           +----+-----+   (attempts < max_retries)
                               |
                               | (attempts >= max_retries)
                               v
                        +-------------+
                        | DEAD_LETTER |
                        +------+------+
                               |
                               | replay_dead_letter_events()
                               v
                          [ PENDING ]
```

### 2.3 Idempotency Enforcement at Destination

To prevent duplicate credits or debits when events are replayed after worker or network interruptions:
- `WalletRepository.credit_wallet_atomic` queries:
  ```sql
  SELECT id FROM wallet_transactions 
  WHERE reference_id = :ref_id 
    AND direction = 'CREDIT' 
    AND user_id = :user_id;
  ```
- If an existing transaction matches, the repository bypasses balance modification and returns the current balance along with the recorded transaction.
- `WalletRepository.debit_wallet_atomic` applies the reciprocal check for `direction = 'DEBIT'`.

---

## 3. CLINICAL DATA REDACTION

In accordance with DISHA/HIPAA compliance and clinical privacy invariants:
- `MongoOutboxManager.enqueue_event` intercepts all payloads before persistence.
- Any field matching `notes`, `clinical_summary`, `prescription_text`, `reasonForVisit`, `reason` (where medical narratives are passed), or `password_hash` is masked with `[REDACTED_CLINICAL_DATA]`.
- Non-clinical operational metadata (`appointment_id`, `patient_id`, `doctor_id`, `appointment_date`, `start_time`, `end_time`, `fee_paise`, `consultation_mode`, `status`) is preserved intact for scheduling parity.

---

## 4. AUDIT CONCLUSION

The MongoDB outbox architecture provides **formal at-least-once delivery with guaranteed idempotent deduplication**. Business transactions in MongoDB are decoupled from PostgreSQL availability while maintaining mathematical ledger parity.
