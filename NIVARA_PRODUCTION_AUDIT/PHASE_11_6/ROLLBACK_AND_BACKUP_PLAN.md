# PHASE 11.6 — ROLLBACK AND BACKUP PLAN

## 1. Pre-Deployment Backup Commands (on `187.126.121.78`)
```bash
mkdir -p /root/nivara_backups
TS=$(date +%F_%H%M)
tar -czf /root/nivara_backups/opt_nivara_app_${TS}.tar.gz -C /opt/nivara app
tar -czf /root/nivara_backups/var_www_nivara_admin_${TS}.tar.gz -C /var/www nivara-admin
```
- Also verify staging MongoDB snapshot (`mongodump` to `/root/nivara_backups/mongo_${TS}`) before any schema/index test.

## 2. Instant Rollback Procedure
```bash
TS=<BACKUP_TIMESTAMP>
rm -rf /opt/nivara/app && tar -xzf /root/nivara_backups/opt_nivara_app_${TS}.tar.gz -C /opt/nivara
rm -rf /var/www/nivara-admin && tar -xzf /root/nivara_backups/var_www_nivara_admin_${TS}.tar.gz -C /var/www
systemctl restart nivara-backend.service nivara-outbox-worker.service nivara-web.service
curl -sf http://127.0.0.1:8001/health
```
- **Git Rollback**: `staging/phase-11-verified` (`bd19005`) and `main`/`stage` (`a840aac`) remain preserved and untouched.
