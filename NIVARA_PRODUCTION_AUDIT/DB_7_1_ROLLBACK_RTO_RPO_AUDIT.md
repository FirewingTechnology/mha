# NIVARA — PHASE DB-7.1: ROLLBACK RTO & RPO AUDIT
## Independent Verification of Recovery Time Objective & Recovery Point Objective

**Repository:** `D:\mha\mha\`  
**Branch:** `remediation/p0-blockers`  
**Audit Date:** 2026-11-23  
**Auditor Roles:** Senior Site Reliability Engineer (SRE), Disaster Recovery Auditor

---

### 1. Executive Summary: RTO vs RPO Precision

In disaster recovery and database cutover planning, **RTO** and **RPO** must never be conflated:
- **RTO (Recovery Time Objective)**: The elapsed wall-clock duration required to restore operational service after declaring a rollback.
- **RPO (Recovery Point Objective)**: The maximum duration of committed transactional data that is permanently lost during a rollback.

---

### 2. Forensic Evaluation of RTO Claims

#### 2.1 The Claim: "RTO < 60 Seconds"
- **Finding**: **PARTIALLY VALIDATED UNDER EXISTING ARCHITECTURE, BUT MISREPRESENTED**.
- **Explanation**:
  - Because the running application is **still writing to MongoDB primary**, "rolling back" does not actually change data routing — MongoDB is already serving all routes!
  - In `cutover_manager.py`:
    ```python
    def trigger_emergency_rollback(self, reason: str = "Unspecified") -> Dict[str, Any]:
        self._mode = CutoverMode.EMERGENCY_ROLLBACK
        self._read_pg_primary = False
        self._postgres_authoritative = False
        self.rollback_events += 1
        return self.get_status()
    ```
  - This in-memory flip takes **< 0.1ms**.
  - **However**: If a true production cutover had occurred where PostgreSQL was primary and MongoDB was secondary, flipping an in-memory flag on one worker does NOT coordinate across multiple cluster workers, does NOT flush in-flight transactions, and does NOT drain pending queues.

---

### 3. Forensic Evaluation of RPO Claims

#### 3.1 The Claim: "Zero Data Loss (RPO = 0)"
- **Finding**: **REJECTED FOR POSTGRESQL-AUTHORITATIVE ARCHITECTURE**.
- **Explanation**:
  1. Under the hypothetical state where PostgreSQL is truly authoritative:
     - New patient registrations, payments, appointments, and live session completions commit to PostgreSQL first.
     - Because inverse sync is asynchronous and non-durable (no transactional outbox), any crash or network fault between PG commit and Mongo sync drops the record.
     - If rollback to MongoDB is triggered, **all dropped events and in-flight un-synced events are permanently lost**.
     - Therefore, **RPO > 0** (estimated at up to the latency window of un-synced transactions plus any failed unretried events).
  2. Under the ACTUAL current state where MongoDB is still primary:
     - All data is in MongoDB anyway. Rolling back loses nothing because nothing was written exclusively to PostgreSQL.
     - But this means cutover to PostgreSQL **never actually occurred in the running code**.

---

### 4. Audit of Rollback Runbook (`DB_7_EMERGENCY_ROLLBACK_RUNBOOK.md`)

Inspection of the operational runbook reveals several critical missing operational safeguards:

| Operational Check | Runbook Status | Production Standard Requirement |
|---|---|---|
| **Replication Watermark Check** | **MISSING** | Verify that MongoDB high-water mark matches PostgreSQL latest LSN |
| **Pending Event Drain** | **MISSING** | Wait for in-flight outbox queue to drain before redirecting traffic |
| **In-Flight Transaction Handling** | **MISSING** | Gracefully terminate active WebRTC calls or pause booking API |
| **Pre-Rollback Reconciliation** | **MISSING** | Run automated financial parity script to compute exact drift amount |
| **Interrupted Rollback Recovery** | **MISSING** | Runbook does not specify how to recover if rollback process fails midway |
| **Distributed Node Coordination** | **MISSING** | In-memory `cutover_manager` state does not propagate across multiple container instances |

---

### 5. Corrective Action & Recommendations

1. **Distributed State Synchronization**: Replace single-process memory flag with a distributed Redis key or Consul/Etcd configuration flag (e.g. `SET config:db_mode "MONGODB_PRIMARY"`) so all cluster workers react synchronously.
2. **Pre-Rollback Ledger Check**: Integrate `reconcile_cross_domain_parity()` into the automated rollback script.
3. **Declare Realistic RPO**: Formally document RPO as **15 minutes** (contingent on hourly ETL reconciliation) until a Transactional Outbox with Kafka/CDC is deployed.
