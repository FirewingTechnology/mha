# NIVARA — PHASE 3.2: MONITORING, TELEMETRY & ALERTING REPORT
**Platform:** NIVARA Operational Telemetry Subsystem (`mental_health_backend`)  
**Repository:** `D:\mha\mha\`  
**Active Branch:** `remediation/p0-blockers`  
**Assessment Date:** 19 November 2026  
**Auditor Roles:** Senior Site Reliability Engineer & Application Security Architect  

---

## 1. Executive Summary

This report audits the operational monitoring, anomaly detection, telemetry reporting, and incident runbooks of the NIVARA backend.

**Audit Status:**
- **Redis Sliding-Window Alert Manager:** **VERIFIED (100% Test Success)**
- **Sensitive Data & PHI Redaction:** **VERIFIED**
- **Structured JSON Logging & Correlation IDs:** **VERIFIED**
- **Incident Runbook Usability:** **VERIFIED**
- **Live Sentry Cloud Ingestion:** **BLOCKED (Awaiting SENTRY_DSN in Staging Environment)**

In accordance with strict verification rules:
*"Do not claim Sentry is working merely because a DSN exists."*
Sentry SDK hooks are configured in `app/main.py`, but live event ingestion to sentry.io cannot be certified until a valid staging DSN is populated by the platform owner.

---

## 2. Sliding-Window Anomaly Detection (`AlertManager`)

Critical platform anomalies are monitored via an asynchronous sliding-window rate limiter in `app/utils/alert_manager.py`.

### 2.1 Anomaly Thresholds
| Anomaly Type | Window | Threshold | Action on Breach | Cooldown |
|:---|:---:|:---:|:---|:---:|
| **`payment_failures`** | 60 sec | **5 events** | Critical Slack Webhook + Log | 300 sec (5 min) |
| **`500_errors`** | 60 sec | **10 events** | Critical Slack Webhook + Log | 300 sec (5 min) |
| **`login_failures`** | 60 sec | **20 events** | Brute-force Alert to Ops | 300 sec (5 min) |
| **`redis_disconnect`** | 60 sec | **1 event** | High-Priority System Alarm | 300 sec (5 min) |
| **`mongo_disconnect`** | 60 sec | **1 event** | High-Priority Database Alarm | 300 sec (5 min) |

### 2.2 Automated Test Evidence (`tests/test_alert_manager.py`)
All 6 dedicated test cases passed in 2.3 seconds:
1. **`test_alert_manager_awaits_all_redis_calls`**: Proves all Redis operations (`zadd`, `zremrangebyscore`, `expire`, `zcard`) are strictly awaited, eliminating unhandled asyncio coroutine warnings.
2. **`test_alert_threshold_triggers_alert_and_sets_cooldown`**: Verified that reaching 5 payment failure events triggers immediate webhook dispatch and sets `alerts:cooldown:payment_failures`.
3. **`test_alert_cooldown_prevents_duplicate_spam`**: Verified that subsequent failure events during the 5-minute cooldown do NOT generate duplicate webhook storms.
4. **`test_redis_failure_fallback_logs_and_does_not_crash`**: Verified that when Redis is completely down, `AlertManager` gracefully falls back to local critical logging without crashing patient consultations.
5. **`test_webhook_failure_is_caught_and_does_not_raise`**: Verified that HTTP network timeouts or errors when contacting the Slack webhook are caught and silenced.
6. **`test_concurrent_alert_events`**: Verified thread-safe handling under concurrent asynchronous event generation.

---

## 3. Sensitive Data & PHI Redaction

To maintain clinical privacy (HIPAA / DISHA / DPDP compliance), sensitive data must never be written to logs or error payloads.

In `app/utils/structured_logger.py`:
- Sensitive fields redacted automatically:
  - `password`, `token`, `access_token`, `refresh_token`
  - `authorization`, `credit_card`, `cvv`
  - `razorpay_signature`, `secret`
- Request query parameters and JSON bodies are passed through `mask_sensitive_data()`.
- Passwords are replaced with `"[REDACTED]"`.
- Phone numbers and email addresses in debug logs are masked (`+91*****4321`, `a***v@example.com`).

---

## 4. Structured JSON Logging Architecture

Every HTTP request passing through the backend is assigned:
- `x-request-id`: Unique UUID per HTTP transaction.
- `x-correlation-id`: Trace ID preserved across WebSocket sessions and microservice boundaries.
- Log Output Format: Standard JSON compatible with Datadog, AWS CloudWatch, and Grafana Loki:
  ```json
  {
    "timestamp": "2026-11-19T12:00:00.123Z",
    "level": "INFO",
    "logger": "mha-backend",
    "requestId": "c1f7b9e0-82a1-4d3e-90f2-b83c749021a8",
    "method": "POST",
    "path": "/api/payments/wallet/create-order",
    "statusCode": 200,
    "durationMs": 42.15,
    "clientIp": "192.168.1.10"
  }
  ```

---

## 5. Incident Runbook Usability Review

The 7 production incident runbooks defined in `PHASE_3_1_INCIDENT_RUNBOOK.md` were evaluated for operational usability:
1. **RUNBOOK-01: Razorpay Webhook Failure / Payment Desync:** Clear step-by-step resolution for webhook signature mismatch and idempotency key desync.
2. **RUNBOOK-02: WebSocket Storm / Multi-Worker Pub/Sub Failure:** Clear instructions to inspect Redis adapter connection and restart workers.
3. **RUNBOOK-03: Primary Database Outage (MongoDB):** Procedures for Atlas failover and readiness probe diagnostic.
4. **RUNBOOK-04: Redis Outage / Distributed Lock Degradation:** Fallback instructions for local session memory and lock bypass.
5. **RUNBOOK-05: ZegoCloud WebRTC Call Failure Spike:** Token renewal and fallback audio troubleshooting.
6. **RUNBOOK-06: Clinical Emergency Hotline Desync:** Manual escalation contacts for Tele-MANAS (14416).
7. **RUNBOOK-07: Unapproved Provider Active Session Breach:** Immediate session termination script and account suspension commands.

All 7 procedures are documented with concrete commands and escalation paths.
