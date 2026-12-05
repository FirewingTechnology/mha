# PHASE 11.1 — VPS SAFETY AUDIT (`187.126.121.78`)

## 1. Live VPS System State (Read-Only Verified)
- **Hostname**: `srv2042726` (`187.126.121.78`)
- **Memory**: `7,940 MiB` total, `3,748 MiB` used, `4,191 MiB` available (`2,047 MiB` swap, `1 MiB` used)
- **Disk (`/`)**: `96G` total, `14G` used, `82G` available (`15%` used)

## 2. Unrelated CloudPanel / Existing Services (DO NOT TOUCH)
- `mystatusads333.com`, `web.mystatusads333.com`, `mystatus.187.126.121.78.nip.io`, `api.187.126.121.78.nip.io` (`127.0.0.1:8000`), `app.187.126.121.78.nip.io`
- CloudPanel global Nginx config and PHP-FPM/MySQL/Varnish services remain untouched.

## 3. Existing NIVARA Staging Stack
- **Process Manager**: `systemd` (no `pm2` installed)
  - `nivara-backend.service` (active/running) -> `127.0.0.1:8001` (`uvicorn`)
  - `nivara-outbox-worker.service` (active/running)
  - `nivara-web.service` (active/running) -> `127.0.0.1:3001` (`next-server`)
  - `nivara-reconcile-ledger.timer` (active/waiting)
- **Nginx Virtual Hosts** (`/etc/nginx/sites-enabled/`):
  - `nivara.187.126.121.78.nip.io.conf` -> HTTPS (Certbot) proxy to `http://127.0.0.1:3001`
  - `nivara-api.187.126.121.78.nip.io.conf` -> HTTPS (Certbot) proxy to `http://127.0.0.1:8001`
  - `nivara-admin.187.126.121.78.nip.io.conf` -> HTTPS (Certbot) static root `/var/www/nivara-admin`
- **Deployment Directory**: `/opt/nivara/app` (non-git directory; requires tarball/archive backup before updating).
- **Port Security**: `127.0.0.1:3001`, `127.0.0.1:8001`, `127.0.0.1:27017`, `127.0.0.1:6379` are bound to loopback only (`postgres` is on `0.0.0.0:5432` — firewall/pg_hba should remain restricted).

## 4. Safety Verdict
**SAFE FOR CONTROLLED STAGING DEPLOYMENT** — ample RAM (`4.1 GiB` free) and disk (`82 GiB` free), isolated loopback ports, existing Certbot HTTPS vhosts, and clean systemd service separation from unrelated CloudPanel sites.
