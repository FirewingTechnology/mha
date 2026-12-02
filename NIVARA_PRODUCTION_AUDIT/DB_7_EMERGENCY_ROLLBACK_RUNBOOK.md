# NIVARA — PHASE DB-7: EMERGENCY ROLLBACK RUNBOOK
## Operational Recovery Procedures, RTO < 60s, Zero Data Loss Protocol

**Repository:** `D:\mha\mha\`  
**Date:** 2026-11-23  
**Phase:** DB-7  
**Author:** Incident Response Lead, Senior Site Reliability Engineer (SRE)

---

### 1. Trigger Conditions

The emergency rollback runbook is activated if any of the following critical thresholds are breached during the controlled pilot:
1. **Database Unavailability**: PostgreSQL primary connection pool exhausted or down for > 30 seconds.
2. **Transaction Error Rate**: HTTP 5xx errors on payment or consultation endpoints exceed 1% over a 5-minute rolling window.
3. **Financial Discrepancy**: Cross-domain reconciler detects `discrepancy_paise > 0`.
4. **Clinical Hazard**: Overlapping slot booking or unapproved practitioner assigned to a patient.

---

### 2. Immediate Rollback Execution (RTO < 60 Seconds)

#### Option A: Zero-Downtime Runtime Toggle (Instantaneous, < 0.1ms)
Execute via administrative command or Python shell on backend:
```python
from app.db.cutover.cutover_manager import cutover_manager
cutover_manager.trigger_emergency_rollback(reason="Incident INC-20261123-01: Latency Spike")
```
- Instantly directs all read and write queries back to MongoDB.
- Requires zero process restarts, container redeployments, or DNS changes.

#### Option B: Environment Variable Overrides
In the hosting deployment dashboard (Render / Kubernetes):
1. Set `POSTGRES_AUTHORITATIVE=false`
2. Set `READ_FROM_POSTGRES_PRIMARY=false`
3. Trigger service rollout.

---

### 3. Data Continuity Verification

Because the **Inverse Dual-Write Synchronizer** mirrored all mutations to MongoDB during Authoritative Mode:
1. All newly registered patients exist in MongoDB `patients`.
2. All wallet topups, balances, and debits exist in MongoDB `wallets` and `wallet_transactions`.
3. All appointments exist in MongoDB `appointments`.
4. All live sessions and receipts exist in MongoDB `live_sessions`.
5. All patient ratings exist in MongoDB `reviews`.

**Zero transactions, bookings, or medical records are lost upon rollback.**
