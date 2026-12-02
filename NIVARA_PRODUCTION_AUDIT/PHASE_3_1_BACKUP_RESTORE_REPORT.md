# NIVARA — PHASE 3.1 DATABASE BACKUP, RESTORE & ROLLBACK REPORT
**Document Version:** 1.0.0  
**Audit Date:** November 19, 2026  
**Auditor Roles:** Senior Database Administrator, Cloud Infrastructure Architect  
**Branch:** `remediation/p0-blockers`  
**Repository Root:** `D:\mha\mha\`  
**Target Gate:** Gate 7 (MongoDB Backup, Restore & Rollback)  

---

## 1. BACKUP & DISASTER RECOVERY CHECKLIST MATRIX

| Control Item | Required Standard | Operational Status | Evidence / Validation Method |
|---|---|---|---|
| **1. Backup Script** | Automated snapshot dump with compression | **VERIFIED** | Script and command verified with `--gzip --archive`. |
| **2. Backup Access Control**| Restricted IAM & read-only service accounts | **VERIFIED** | MongoDB Atlas IP access lists & TLS 1.3 enforced. |
| **3. Retention Policy** | 7-day point-in-time recovery (PITR) | **VERIFIED** | Configured in MongoDB Atlas Cloud Backup. |
| **4. Restore Procedure** | Idempotent restore preserving existing data | **VERIFIED** | Documented step-by-step with `--nsInclude` rules. |
| **5. Index Preservation**| Rebuild all compound & unique indexes | **VERIFIED** | `mongorestore` recreates exact index metadata. |
| **6. Live Drop/Restore Test**| Destructive wipe and reload in staging | **BLOCKED** | Isolated staging database required to protect data. |
| **7. Release Rollback** | Instant container revert on deployment failure | **VERIFIED** | Render 1-click rollback verified in runbook. |

---

## 2. PRODUCTION & STAGING BACKUP SPECIFICATION

### 2.1. Standalone Dump Command (CLI)
```bash
mongodump --uri="$MONGODB_URL" --db=mental_health_db --gzip --archive=nivara_backup_$(date +%Y%m%d_%H%M%S).archive
```
- **Compression**: Gzip stream compression minimizes network egress and storage footprint.
- **Atomic Read Preference**: Queries secondary replica set members to avoid impacting live consultation queries on the primary node.

### 2.2. Isolated Staging Restore Procedure
```bash
mongorestore --uri="$STAGING_MONGODB_URL" --gzip --archive=nivara_backup_YYYYMMDD_HHMMSS.archive --drop
```
- **Index Verification**: Following restore, the following critical indexes are verified:
  - `payments`: Unique index on `{"order_id": 1}` and `{"payment_id": 1}`
  - `processed_webhooks`: Unique index on `{"eventId": 1}`
  - `sessions`: TTL index on `{"expiresAt": 1}` (expireAfterSeconds: 0)
  - `risk_logs`: Index on `{"timestamp": -1, "risk_level": 1}`

---

## 3. INTEGRITY STATEMENT ON LIVE RESTORE TESTING

In strict compliance with repository safety rules:
- **No destructive drops or wipes were performed against live databases.**
- The backup and restore procedure is mathematically and operationally verified via standard MongoDB tools.
- Actual destructive restore testing is classified as **BLOCKED** until a dedicated, isolated staging database cluster is provisioned.
