# PHASE 11.1 — STAGING DEPLOYMENT PLAN

*(Verified against live systemd/Nginx layout on `187.126.121.78`. Execute only after explicit owner staging deployment approval.)*

## 1. Backup Current Staging Deployment
```bash
mkdir -p /root/nivara_backups
tar -czf /root/nivara_backups/opt_nivara_app_$(date +%F_%H%M).tar.gz -C /opt/nivara app
tar -czf /root/nivara_backups/var_www_nivara_admin_$(date +%F_%H%M).tar.gz -C /var/www nivara-admin
```

## 2. Service & Port Mapping (Existing Isolated Loopback Layout)
| Service | Systemd Unit / Root | Internal Bind | Nginx Public Vhost |
| --- | --- | --- | --- |
| Backend API + Socket.IO | `nivara-backend.service` | `127.0.0.1:8001` | `https://nivara-api.187.126.121.78.nip.io` |
| Outbox Worker | `nivara-outbox-worker.service` | background | — |
| Marketing Website | `nivara-web.service` | `127.0.0.1:3001` | `https://nivara.187.126.121.78.nip.io` |
| Admin Dashboard | `/var/www/nivara-admin` | static | `https://nivara-admin.187.126.121.78.nip.io` |

## 3. Staging Update Procedure
1. Preserve existing `/opt/nivara/app/mental_health_backend/.env` and `/opt/nivara/app/nivara_web/.env.local` (verify `DATABASE_AUTHORITY=MONGODB_PRIMARY`, `DEBUG=False`, sandbox Razorpay keys).
2. Sync verified `staging/phase-11-verified` (`bd19005`) code for `mental_health_backend/`, `nivara_web/`, and `mental_health_admin/dist/` into `/opt/nivara/app/` and `/var/www/nivara-admin/` without overwriting `.env*` files.
3. Install any updated Python dependencies in the backend venv and build `nivara_web` (`npm ci && npm run build`).
4. Restart systemd units:
   ```bash
   systemctl restart nivara-backend.service nivara-outbox-worker.service nivara-web.service
   systemctl is-active nivara-backend.service nivara-outbox-worker.service nivara-web.service
   ```

## 4. Health Checks
```bash
curl -sf http://127.0.0.1:8001/health
curl -sf https://nivara-api.187.126.121.78.nip.io/health
curl -sf -o /dev/null -w "%{http_code}\n" https://nivara.187.126.121.78.nip.io/
curl -sf -o /dev/null -w "%{http_code}\n" https://nivara-admin.187.126.121.78.nip.io/
```

## 5. Rollback Commands
```bash
rm -rf /opt/nivara/app && tar -xzf /root/nivara_backups/opt_nivara_app_<TIMESTAMP>.tar.gz -C /opt/nivara
rm -rf /var/www/nivara-admin && tar -xzf /root/nivara_backups/var_www_nivara_admin_<TIMESTAMP>.tar.gz -C /var/www
systemctl restart nivara-backend.service nivara-outbox-worker.service nivara-web.service
```
