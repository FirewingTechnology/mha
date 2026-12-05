# PHASE 11.1 — VPS SAFETY AUDIT (`187.126.121.78`)

## 1. Live SSH Inspection Result
- **Command attempted**: `ssh -o BatchMode=yes -o ConnectTimeout=8 root@187.126.121.78 "..."`
- **Observed Result**: `root@187.126.121.78: Permission denied (publickey,password).` (exit `1`)
- No non-interactive SSH key or password was available in this environment.

## 2. Unverified VPS State (Must Be Checked by Owner Before Deployment)
Because SSH access was denied in non-interactive mode, the following live state on `187.126.121.78` could **not** be directly inspected here:
- Existing CloudPanel sites and document roots
- Existing Nginx virtual hosts (`/etc/nginx/sites-enabled/` / `/etc/nginx/conf.d/`)
- Active listening ports (`ss -tulpn`) and running PM2/systemd processes
- Available RAM (`free -m`) and root disk space (`df -h /`)
- Exact path and service manager of the existing NIVARA website deployment
- On-host backup snapshots

## 3. Mandatory Safety Guardrails
- Do **not** overwrite the existing website or alter CloudPanel global Nginx configuration without owner approval.
- Do **not** expose internal Node.js (`nivara_web`, `mental_health_admin`) or FastAPI (`uvicorn`) ports publicly; bind internal services to `127.0.0.1` behind Nginx TLS.
- Deploy Phase 11 changes to an isolated staging directory/subdomain or after verifying backup/rollback of the current `a840aac` deployment.
