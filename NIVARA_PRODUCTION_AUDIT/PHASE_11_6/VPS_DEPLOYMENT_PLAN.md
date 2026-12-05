# PHASE 11.6 — HOSTINGER VPS STAGING DEPLOYMENT PLAN (`187.126.121.78`)

*(Preparation only — do not execute on VPS without explicit owner authorization.)*

## 1. Host & CloudPanel Isolation
- **Existing CloudPanel / Unrelated Sites (DO NOT MODIFY)**:
  - `mystatusads333.com`, `web.mystatusads333.com`, `mystatus.187.126.121.78.nip.io`, `api.187.126.121.78.nip.io` (`127.0.0.1:8000`), `app.187.126.121.78.nip.io`
- **NIVARA Staging Stack (Observed in Phase 11.1 Read-Only Audit)**:
  - `nivara-backend.service` (systemd, `127.0.0.1:8001`) → Nginx HTTPS `nivara-api.187.126.121.78.nip.io`
  - `nivara-outbox-worker.service` (systemd background worker)
  - `nivara-web.service` (systemd, `127.0.0.1:3001`) → Nginx HTTPS `nivara.187.126.121.78.nip.io`
  - Admin static root `/var/www/nivara-admin` → Nginx HTTPS `nivara-admin.187.126.121.78.nip.io`
  - Staging directory: `/opt/nivara/app`

## 2. Deployment Steps (After Owner Approval & Commit)
1. **Take Pre-Deploy Backups** (see `ROLLBACK_AND_BACKUP_PLAN.md`).
2. **Sync Verified Code** from `remediation/phase-11-3-p0-p1` into `/opt/nivara/app` (preserving `.env` and `.env.local`!).
3. **Update Backend Dependencies & Restart**:
   ```bash
   /opt/nivara/venv/bin/pip install -r /opt/nivara/app/mental_health_backend/requirements.txt
   systemctl restart nivara-backend.service nivara-outbox-worker.service
   ```
4. **Build & Restart Website + Admin**:
   ```bash
   cd /opt/nivara/app/nivara_web && npm ci && npm run build
   systemctl restart nivara-web.service
   cd /opt/nivara/app/mental_health_admin && npm ci && npm run build
   rsync -a --delete dist/ /var/www/nivara-admin/
   ```
5. **Verify Health Checks**:
   ```bash
   curl -sf http://127.0.0.1:8001/health
   curl -sf https://nivara-api.187.126.121.78.nip.io/readiness
   curl -sf -o /dev/null -w "%{http_code}\n" https://nivara.187.126.121.78.nip.io/
   curl -sf -o /dev/null -w "%{http_code}\n" https://nivara-admin.187.126.121.78.nip.io/
   ```
