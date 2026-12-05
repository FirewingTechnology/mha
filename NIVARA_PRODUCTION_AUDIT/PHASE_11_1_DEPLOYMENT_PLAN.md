# PHASE 11.1 — STAGING DEPLOYMENT PLAN

*(For execution only AFTER explicit owner approval and interactive SSH verification of `187.126.121.78`.)*

## 1. Pre-Deploy VPS Verification & Backup
```bash
ssh root@187.126.121.78
hostname && free -m && df -h /
ss -tulpn
pm2 list
ls -la /etc/nginx/sites-enabled/
# Snapshot current staging checkout/build before updating:
git rev-parse HEAD > /root/nivara_pre_phase11_commit.txt
tar -czf /root/nivara_staging_backup_$(date +%F_%H%M).tar.gz /path/to/nivara/staging
```

## 2. Service & Port Mapping (Internal `127.0.0.1` Only)
| Service | Internal Bind | Public Exposure |
| --- | --- | --- |
| `nivara-backend` (FastAPI + Socket.IO) | `127.0.0.1:8000` | Proxied via Nginx `/api/` & `/socket.io/` |
| `nivara-web` (`nivara_web` Next.js) | `127.0.0.1:3000` | Proxied via Nginx `/` |
| `nivara-admin` (`mental_health_admin` static `dist/`) | Nginx root / `/admin` | Served over HTTPS via Nginx |

## 3. Required Environment Variables (Staging Isolated Only)
From `mental_health_backend/.env.example`:
- **Runtime**: `ENVIRONMENT=staging`, `DEBUG=False`, `HOST=127.0.0.1`, `PORT=8000`, `DATABASE_AUTHORITY=MONGODB_PRIMARY`
- **Database/Cache (Staging Isolated)**: `MONGODB_URI`, `REDIS_URL`, `REDIS_SOCKETIO_URL`, `ENABLE_REDIS_SOCKETIO=true`
- **Crypto**: `JWE_SECRET_KEY`, `FERNET_SECRET`, `SECRET_KEY`, `SESSION_SECRET`
- **CORS & Policy**: `ALLOWED_ORIGINS`, `PLATFORM_COMMISSION_PERCENT=15`, `MIN_SESSION_RESERVE_MINUTES=5`
- **Sandbox/Staging Providers**: `RAZORPAY_KEY_ID` (`rzp_test_*`), `RAZORPAY_KEY_SECRET`, `RAZORPAY_WEBHOOK_SECRET`, `ZEGO_APP_ID`, `ZEGO_SERVER_SECRET`, `GROQ_API_KEY`, `CLOUDINARY_*`

## 4. PM2 & Nginx Routing
- **PM2**:
  - `pm2 start "uvicorn app.main:app --host 127.0.0.1 --port 8000" --name nivara-backend`
  - `pm2 start "npm run start -- -H 127.0.0.1 -p 3000" --name nivara-web`
  - `pm2 save`
- **Nginx**: Route staging vhost over HTTPS (443) to `127.0.0.1:3000` (`/`), `127.0.0.1:8000` (`/api/`, `/socket.io/`), and `mental_health_admin/dist` with WebSocket upgrade headers (`Upgrade`, `Connection "upgrade"`).

## 5. Health Checks
```bash
curl -sf http://127.0.0.1:8000/health
curl -sf http://127.0.0.1:3000/ | head -n 5
curl -sf http://127.0.0.1:3000/sitemap.xml
```

## 6. Rollback Commands
```bash
cd /path/to/nivara/staging
git checkout $(cat /root/nivara_pre_phase11_commit.txt)
pm2 restart nivara-backend nivara-web
```
