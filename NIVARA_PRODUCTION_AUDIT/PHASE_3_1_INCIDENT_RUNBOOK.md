# NIVARA — PHASE 3.1 OPERATIONAL INCIDENT RUNBOOK
**Document Version:** 1.0.0  
**Audit Date:** November 19, 2026  
**Auditor Roles:** Site Reliability Engineer, Application Security Incident Commander  
**Branch:** `remediation/p0-blockers`  
**Repository Root:** `D:\mha\mha\`  
**Target Gate:** Gate 8 (Monitoring & Incident Response)  

---

## 1. PURPOSE & INCIDENT SEVERITY MATRIX

This operational runbook defines immediate containment, diagnosis, resolution, and recovery procedures for the 7 critical failure modes identified during Phase 3.1.

| Severity | Definition | Target MTTA (Ack) | Target MTTR (Resolve) | Incident Commander |
|---|---|---|---|---|
| **P0 — Critical** | Platform outage, financial leakage, unauthorized PHI exposure, crisis escalation failure. | < 5 minutes | < 30 minutes | CTO / Lead Security Architect |
| **P1 — High** | Teleconsultation failure affecting multiple users, payment gateway degradation. | < 15 minutes | < 2 hours | Senior DevOps / Backend Lead |
| **P2 — Medium** | Isolated consultation disconnect, delayed non-critical alerts. | < 1 hour | < 8 hours | On-Call Engineer |

---

## 2. STANDARD INCIDENT PROTOCOLS (7 SCENARIOS)

---

### Incident 1: Payment Failures & Gateway Degradation
- **Detection Signal**: `AlertManager` triggers `payment_failures > 5` in 60s; Razorpay webhook returns HTTP 4xx/5xx.
- **Immediate Containment**:
  1. Check Razorpay Status Page (`status.razorpay.com`).
  2. If client callback is failing, verify if webhooks are succeeding (double-barrier resilience).
- **Diagnosis & Fix**:
  - Inspect `payments` collection for failure error codes.
  - If webhook secret mismatch: Verify `RAZORPAY_WEBHOOK_SECRET` in Render.
- **Recovery**: Users re-attempt checkout; idempotent retry prevents duplicate debits.

---

### Incident 2: Wallet Inconsistencies & Ledger Mismatches
- **Detection Signal**: Consultation settlement logs status `MISMATCH_ALERT` (`gross_paise != prof_earning_paise + platform_comm_paise`).
- **Immediate Containment**:
  1. Flag affected consultation session for manual audit in `admin_control_routes.py`.
- **Diagnosis & Fix**:
  - Run database query: `db.live_sessions.find({"reconciliationStatus": "MISMATCH_ALERT"})`.
  - Re-compute integer paise using formula: `prof_paise = gross_paise - platform_paise`.
- **Recovery**: Execute adjustment credit or debit via Admin Wallet Management.

---

### Incident 3: Consultation Interruption (RTC / Network Drop)
- **Detection Signal**: Session heartbeat `/ping` stops arriving for > 60s; Socket.IO disconnect event received.
- **Immediate Containment**:
  1. The server ping engine pauses billing and allows a 60-second grace reconnection window.
  2. If reconnect fails, invoke `finalize_consultation_session(session_id, reason="NETWORK_TIMEOUT")`.
- **Diagnosis & Fix**:
  - Verify ZegoCloud signaling status in Zego Console.
  - Check client IP network switch logs in structured logging.
- **Recovery**: Authoritative timer settles only for actual active minutes connected.

---

### Incident 4: Unauthorized Provider Access Attempt
- **Detection Signal**: HTTP 403 Forbidden on `/api/live_sessions/set_status` or `/api/admin/*`.
- **Immediate Containment**:
  1. Automatically log `audit_logs` entry with client IP, user ID, and requested endpoint.
  2. If repeated > 5 times in 1 minute, rate limiter temporarily bans IP.
- **Diagnosis & Fix**:
  - Check if provider is unapproved (`isApproved: False`).
  - Contact provider to verify identity credentials.
- **Recovery**: Admin approves legitimate provider via `mental_health_admin/`.

---

### Incident 5: Suspected Data Exposure or PHI Leak
- **Detection Signal**: Anomaly alert in structured logs; unauthorized database query volume.
- **Immediate Containment**:
  1. Rotate `SECRET_KEY`, `SESSION_SECRET`, and `JWE_SECRET_KEY` immediately (invalidates all active sessions).
  2. Restrict MongoDB Atlas IP whitelist to trusted backend instances only.
- **Diagnosis & Fix**:
  - Query `audit_logs` collection for `SAFETY_EVENT_ACCESSED` or user profile dumps.
- **Recovery**: Document incident under DISHA / ISO 27001 data breach protocol.

---

### Incident 6: Redis / Database Outage
- **Detection Signal**: `/readiness` probe returns HTTP 503; `AlertManager` logs `mongo_disconnect` or `redis_disconnect`.
- **Immediate Containment**:
  1. Render traffic router stops routing new requests to failing instances.
  2. In-memory fallback handles emergency rate limiting without crashing.
- **Diagnosis & Fix**:
  - Check MongoDB Atlas cluster health; verify replica set failover to secondary.
  - Check Upstash Redis connection quotas.
- **Recovery**: Once database connectivity restores, `/readiness` probe auto-recovers to HTTP 200.

---

### Incident 7: Crisis Escalation Failure
- **Detection Signal**: `risk_logs_collection` insertion failure or helpline payload dispatch timeout.
- **Immediate Containment**:
  1. Fail-Safe Principle: If database logging fails, client-facing endpoint immediately returns the hardcoded fallback helpline package (Tele-MANAS 14416).
- **Diagnosis & Fix**:
  - Check database write permissions on `risk_logs`.
- **Recovery**: Safety guidance is guaranteed to display to the user regardless of backend exceptions.
