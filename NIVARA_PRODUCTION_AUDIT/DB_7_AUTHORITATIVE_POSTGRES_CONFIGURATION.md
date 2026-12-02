# NIVARA — PHASE DB-7: AUTHORITATIVE POSTGRESQL CONFIGURATION
## Production Runtime Parameters, Feature Flags & Health Telemetry

**Repository:** `D:\mha\mha\`  
**Date:** 2026-11-23  
**Phase:** DB-7  
**Author:** DevOps Lead, Senior Cloud Infrastructure Architect

---

### 1. Operational Environment Configuration

When operating under Authoritative PostgreSQL Primary Mode, the backend runtime utilizes the following verified configuration matrix:

```bash
# Authoritative PostgreSQL Database Engine
POSTGRES_HOST=postgres-service.internal
POSTGRES_PORT=5432
POSTGRES_DB=mha_production
POSTGRES_USER=mha_db_user
POSTGRES_PASSWORD=<SECURE_ENV_SECRET>
POSTGRES_SSLMODE=require
DATABASE_URL=postgresql+asyncpg://mha_db_user:<SECURE_ENV_SECRET>@postgres-service.internal:5432/mha_production

# Cutover Control Flags
POSTGRES_AUTHORITATIVE=true
READ_FROM_POSTGRES_PRIMARY=true
DUAL_WRITE_ENABLED=true
INVERSE_SYNC_ENABLED=true

# MongoDB Shadow Replica & RTC Archive
MONGO_URI=mongodb+srv://<SECURE_ENV_SECRET>@cluster0.mongodb.net/mha_production
MONGO_DB=mha_production

# Redis Cache & Concurrency Lock
REDIS_URL=redis://redis-service.internal:6379
```

---

### 2. Runtime State Machine & Telemetry

The `CutoverManager` (`app/db/cutover/cutover_manager.py`) coordinates operational states:
- `SHADOW_DUAL_WRITE`: MongoDB Primary, PostgreSQL Shadow.
- `DRY_RUN_READ_POSTGRES`: Dual-Read active (PostgreSQL first, MongoDB fallback).
- `POSTGRES_AUTHORITATIVE`: **Active in Phase DB-7**. Structured writes land in PostgreSQL primary.
- `EMERGENCY_ROLLBACK`: Instantaneous reversion to MongoDB primary.

#### Health Endpoint Integration (`GET /health`):
```json
{
  "status": "ok",
  "mongo": "healthy",
  "redis": "healthy",
  "storage": "healthy",
  "queue": "healthy",
  "postgres": "healthy",
  "cutover_mode": "POSTGRES_AUTHORITATIVE",
  "postgres_authoritative": true
}
```
All Kubernetes / Render liveness and readiness probes incorporate PostgreSQL and MongoDB connectivity checks.
