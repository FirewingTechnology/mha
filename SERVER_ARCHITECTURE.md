# Mental Health Application - Server Architecture & Deployment Guide

## 1. SYSTEM ARCHITECTURE OVERVIEW

```
┌─────────────────────────────────────────────────────────────────┐
│                    CLIENT LAYER                                 │
├────────────────────┬────────────────────┬──────────────────────┤
│   Web Browser      │   Mobile App       │   Admin Dashboard    │
│   (React/Vue)      │   (Flutter)        │   (React/Vue)        │
└─────────┬──────────┴────────┬───────────┴──────────────┬────────┘
          │                   │                          │
          └───────────────────┼──────────────────────────┘
                              │ HTTPS/WSS
                              ▼
        ┌─────────────────────────────────────────┐
        │     REVERSE PROXY (Nginx/Apache)        │
        │  - SSL/TLS Termination                  │
        │  - Rate Limiting                        │
        │  - Load Balancing                       │
        │  - Static File Serving                  │
        └────────────┬────────────────────────────┘
                     │
        ┌────────────┴────────────────────┐
        │                                 │
        ▼                                 ▼
   ┌──────────────┐          ┌──────────────────┐
   │   Backend    │          │  WebSocket       │
   │   API        │          │  Server (Socket) │
   │ (FastAPI)    │          │  (Socket.IO)     │
   │ Port: 8000   │          │  Port: 5000      │
   └──────┬───────┘          └────────┬─────────┘
          │                           │
          └─────────────┬─────────────┘
                        │
                        ▼
        ┌──────────────────────────────────┐
        │   PostgreSQL Database            │
        │   - User Data                    │
        │   - Chat Messages                │
        │   - Appointments                 │
        │   - Transactions                 │
        │   - Sessions                     │
        └──────────────────────────────────┘
                        │
        ┌───────────────┴───────────────┐
        │                               │
        ▼                               ▼
   ┌──────────────┐          ┌──────────────────┐
   │ Redis Cache  │          │ File Storage     │
   │ - Sessions   │          │ (Local/S3-like)  │
   │ - OTP Cache  │          │ - Profiles Pics  │
   │ - Rate Limit │          │ - Documents      │
   └──────────────┘          └──────────────────┘
```

---

## 2. HOSTINGER VPS RECOMMENDATIONS

### Option 1: MINIMUM (For Small Scale - up to 1000 users)
**Hostinger Business VPS**
- **CPU**: 2 vCores (2.5 GHz)
- **RAM**: 4 GB
- **Storage**: 60 GB SSD
- **Bandwidth**: 4 TB/month
- **Price**: ~$3.99-4.99/month
- **Use Case**: Development, Small pilot

### Option 2: RECOMMENDED (For Growth - up to 5000 users)
**Hostinger Professional VPS** ⭐ BEST FOR YOUR PROJECT
- **CPU**: 4 vCores (3.5 GHz)
- **RAM**: 8 GB
- **Storage**: 160 GB SSD
- **Bandwidth**: 5 TB/month
- **Price**: ~$7.99-9.99/month
- **Use Case**: Production, Good performance

### Option 3: ENTERPRISE (For Large Scale - 10000+ users)
**Hostinger Enterprise VPS**
- **CPU**: 8 vCores (3.5 GHz)
- **RAM**: 16 GB
- **Storage**: 320 GB SSD
- **Bandwidth**: 10 TB/month
- **Price**: ~$15.99-19.99/month
- **Use Case**: High traffic, Multiple services

### WHY HOSTINGER?
✅ Affordable pricing  
✅ 99.9% uptime SLA  
✅ Easy scaling  
✅ Managed backups available  
✅ Good support  
✅ DDoS protection  

---

## 3. VPS SETUP REQUIREMENTS

### Server Specifications for Option 2 (Recommended):

| Component | Specification |
|-----------|---------------|
| **OS** | Ubuntu 22.04 LTS or Debian 11+ |
| **CPU** | 4 vCores minimum |
| **RAM** | 8 GB minimum |
| **Storage** | 160 GB SSD (OS: 20GB, PostgreSQL: 50GB, Apps: 30GB, Backups: 60GB) |
| **Network** | 1 Gbps, 5TB/month bandwidth |
| **Backup** | Daily automated backups |

---

## 4. SOFTWARE STACK & DEPENDENCIES

### On VPS, Install:

```bash
# System Updates
sudo apt update && sudo apt upgrade -y

# Programming Languages & Runtime
- Python 3.11+ (for FastAPI backend)
- Node.js 18+ LTS (for npm packages)

# Web Server
- Nginx (reverse proxy, static files)

# Database
- PostgreSQL 15+ (primary database)
- Redis 7+ (caching & sessions)

# Process Manager
- Supervisor or PM2 (manage Node/Python processes)
- Systemd (service management)

# Monitoring & Logging
- UFW (firewall)
- Certbot (SSL certificates)
- Logrotate (log management)

# Optional
- Postfix (email delivery)
- Fail2Ban (security)
```

---

## 5. DEPLOYMENT ARCHITECTURE

### Directory Structure on VPS:

```
/home/appuser/
├── mental_health_backend/          # FastAPI backend
│   ├── app/
│   ├── requirements.txt
│   ├── run.py
│   └── .env
├── mental_health_frontend/         # React frontend
│   ├── dist/                       # Built files
│   ├── package.json
│   └── .env
├── scripts/
│   ├── deploy.sh
│   ├── backup.sh
│   └── monitor.sh
├── nginx/
│   └── mental_health.conf
├── postgres/
│   └── backup/
└── logs/
    ├── backend.log
    ├── frontend.log
    └── nginx.log
```

---

## 6. DATABASE MIGRATION (MongoDB → PostgreSQL)

### Schema Design:

```sql
-- Users Table (replaces patient/doctor/counselor collections)
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) UNIQUE NOT NULL,
    username VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(50) NOT NULL, -- 'patient', 'doctor', 'counselor', 'admin'
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    phone_number VARCHAR(20),
    profile_picture_url TEXT,
    bio TEXT,
    is_verified BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX (email),
    INDEX (role),
    INDEX (created_at)
);

-- Chat Messages Table
CREATE TABLE chat_messages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sender_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    receiver_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    message TEXT NOT NULL,
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX (sender_id, receiver_id, created_at)
);

-- Appointments Table
CREATE TABLE appointments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    patient_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    doctor_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    appointment_date TIMESTAMP NOT NULL,
    status VARCHAR(50) DEFAULT 'scheduled', -- pending, scheduled, completed, cancelled
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX (patient_id, doctor_id, appointment_date)
);

-- Sessions Table
CREATE TABLE sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    access_token TEXT NOT NULL UNIQUE,
    refresh_token TEXT NOT NULL UNIQUE,
    expires_at TIMESTAMP NOT NULL,
    ip_address VARCHAR(45),
    user_agent TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX (user_id, is_active)
);

-- Prescriptions Table
CREATE TABLE prescriptions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    patient_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    doctor_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    medicine_name VARCHAR(255) NOT NULL,
    dosage VARCHAR(100),
    frequency VARCHAR(100),
    duration_days INTEGER,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX (patient_id, doctor_id)
);

-- Call Sessions Table
CREATE TABLE call_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    initiator_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    receiver_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    call_type VARCHAR(50), -- 'audio', 'video'
    status VARCHAR(50) DEFAULT 'initiated',
    start_time TIMESTAMP,
    end_time TIMESTAMP,
    duration_seconds INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX (initiator_id, receiver_id, created_at)
);

-- Wallet/Transactions Table
CREATE TABLE transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    amount DECIMAL(10, 2),
    type VARCHAR(50), -- 'credit', 'debit', 'payment'
    status VARCHAR(50) DEFAULT 'completed',
    reference_id VARCHAR(255),
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX (user_id, created_at)
);
```

---

## 7. DEPLOYMENT STEPS

### Step 1: VPS Initial Setup
```bash
# SSH into VPS
ssh root@your_vps_ip

# Create app user
useradd -m -s /bin/bash appuser
usermod -aG sudo appuser
sudo su - appuser

# Install dependencies
sudo apt update && sudo apt upgrade -y
sudo apt install -y python3.11 python3.11-venv python3-pip
sudo apt install -y nodejs npm
sudo apt install -y postgresql postgresql-contrib
sudo apt install -y redis-server
sudo apt install -y nginx
sudo apt install -y certbot python3-certbot-nginx
sudo apt install -y supervisor
```

### Step 2: PostgreSQL Setup
```bash
sudo -u postgres psql

# Inside PostgreSQL
CREATE DATABASE mental_health;
CREATE USER appuser WITH PASSWORD 'strong_password_here';
GRANT ALL PRIVILEGES ON DATABASE mental_health TO appuser;
\q
```

### Step 3: Backend Deployment
```bash
cd /home/appuser
git clone https://github.com/your_repo/mental_health_backend.git
cd mental_health_backend

# Create virtual environment
python3.11 -m venv venv
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Create .env file
cat > .env << EOF
DATABASE_URL=postgresql://appuser:strong_password@localhost:5432/mental_health
REDIS_URL=redis://localhost:6379/0
SECRET_KEY=your_secret_key_here
JWT_ALGORITHM=HS256
EOF

# Test run
python run.py
```

### Step 4: Frontend Deployment
```bash
cd /home/appuser
git clone https://github.com/your_repo/mental_health_frontend.git
cd mental_health_frontend

# Build
npm install
npm run build

# Output will be in 'dist' folder
```

### Step 5: Nginx Configuration
Create `/etc/nginx/sites-available/mental_health.conf`:

```nginx
upstream backend {
    server 127.0.0.1:8000;
}

upstream websocket {
    server 127.0.0.1:5000;
}

server {
    listen 80;
    server_name your_domain.com www.your_domain.com;
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name your_domain.com www.your_domain.com;

    # SSL Certificates
    ssl_certificate /etc/letsencrypt/live/your_domain.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/your_domain.com/privkey.pem;
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;

    # Gzip compression
    gzip on;
    gzip_types text/plain text/css text/xml text/javascript 
               application/x-javascript application/xml+rss 
               application/json application/javascript;

    # Frontend
    location / {
        root /home/appuser/mental_health_frontend/dist;
        try_files $uri $uri/ /index.html;
        expires 1d;
        add_header Cache-Control "public, immutable";
    }

    # API Backend
    location /api/ {
        proxy_pass http://backend;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_connect_timeout 60s;
        proxy_send_timeout 60s;
        proxy_read_timeout 60s;
    }

    # WebSocket
    location /socket.io {
        proxy_pass http://websocket/socket.io;
        proxy_http_version 1.1;
        proxy_buffering off;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "Upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }

    # Security headers
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;
    add_header Referrer-Policy "no-referrer-when-downgrade" always;
}
```

Enable the site:
```bash
sudo ln -s /etc/nginx/sites-available/mental_health.conf /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx
```

### Step 6: SSL Certificate Setup
```bash
sudo certbot certonly --nginx -d your_domain.com -d www.your_domain.com
sudo systemctl restart nginx
```

### Step 7: Supervisor Configuration
Create `/etc/supervisor/conf.d/mental_health_backend.conf`:

```ini
[program:mental_health_backend]
directory=/home/appuser/mental_health_backend
command=/home/appuser/mental_health_backend/venv/bin/python run.py
user=appuser
autostart=true
autorestart=true
stderr_logfile=/home/appuser/logs/backend.log
stdout_logfile=/home/appuser/logs/backend.log
environment=DATABASE_URL=postgresql://appuser:password@localhost:5432/mental_health
```

Enable and start:
```bash
sudo supervisorctl reread
sudo supervisorctl update
sudo supervisorctl start mental_health_backend
```

---

## 8. FIREWALL CONFIGURATION

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow ssh
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw allow 5432/tcp from 127.0.0.1  # PostgreSQL local only
sudo ufw allow 6379/tcp from 127.0.0.1  # Redis local only
sudo ufw enable
```

---

## 9. BACKUP & MONITORING

### Daily Database Backup
Create `/home/appuser/scripts/backup.sh`:

```bash
#!/bin/bash
BACKUP_DIR="/home/appuser/backups"
DATE=$(date +%Y%m%d_%H%M%S)

mkdir -p $BACKUP_DIR

# PostgreSQL backup
pg_dump -U appuser mental_health | gzip > $BACKUP_DIR/mental_health_$DATE.sql.gz

# Keep only last 7 days
find $BACKUP_DIR -name "mental_health_*.sql.gz" -mtime +7 -delete

echo "Backup completed at $DATE"
```

Add to crontab:
```bash
crontab -e
0 2 * * * /home/appuser/scripts/backup.sh  # Daily at 2 AM
```

### Monitoring Setup
```bash
# Install Htop
sudo apt install htop

# Install Status Monitor
sudo apt install net-tools

# Monitor disk space
df -h

# Monitor logs
tail -f /home/appuser/logs/backend.log
```

---

## 10. PERFORMANCE OPTIMIZATION

```ini
# PostgreSQL tuning (/etc/postgresql/15/main/postgresql.conf)
shared_buffers = 2GB           # 25% of RAM
effective_cache_size = 6GB     # 75% of RAM
maintenance_work_mem = 512MB
random_page_cost = 1.1
effective_io_concurrency = 200
work_mem = 10485kB

# Redis optimization
maxmemory 2gb
maxmemory-policy allkeys-lru
```

---

## 11. THIRD-PARTY API PRICING

### A. VIDEO/AUDIO CALLING APIS

#### Option 1: Zego Cloud (RECOMMENDED) ⭐
**Best for: Mental Health App with high quality video/audio**

| Feature | Pricing |
|---------|---------|
| 1-to-1 Video Call | $0.0080 per minute |
| Group Video Call | $0.0100 per minute (per user) |
| Audio Only Call | $0.0025 per minute |
| Free Tier | 200 minutes/month |
| Backup Minutes | $30 per 10,000 minutes |

**Example Costs:**
- 1000 users, 10 min calls/month each = 10,000 minutes = ~$80-100/month
- 500 users, 20 min calls/month each = 10,000 minutes = ~$80-100/month

---

#### Option 2: Twilio (Reliable Alternative)
**Best for: Enterprise-grade reliability**

| Feature | Pricing |
|---------|---------|
| Video Minutes | $0.0100 per minute (participant) |
| Audio Minutes | $0.0085 per minute |
| Group Rooms | Variable (P2P cheaper) |
| Free Trial | $15 credits |
| Pay-as-you-go | Volume discounts 10%+ |

**Example Costs:**
- 500 concurrent users, avg 15 min/month = ~$75-150/month

---

#### Option 3: Jitsi Meet (FREE - Self-Hosted)
**Best for: Budget-conscious, Privacy-focused**

| Feature | Pricing |
|---------|---------|
| Hosting | FREE (open-source) |
| Infrastructure | Cost of VPS only |
| Bandwidth | Included in VPS |
| Setup Complexity | Medium (need Docker) |

**Example Costs:**
- Additional $0 (covered by VPS bandwidth)
- One-time setup: 2-4 hours developer time

---

#### Option 4: Google Meet API (NOT RECOMMENDED for app integration)
**Best for: Business meetings only - requires expensive enterprise plan**

| Feature | Pricing |
|---------|---------|
| Meet API | $6 per user/month (minimum) |
| Bandwidth | Included |
| Quality | Good but limited |

---

### B. PAYMENT PROCESSING

#### Razorpay (CURRENT - Recommended for India) ✅
| Feature | Pricing |
|---------|---------|
| Transaction Fee | 1.18% + ₹5-10 per transaction |
| UPI Payments | 0.9% + ₹5 |
| Settlements | 1 day (standard) |
| Free Setup | Yes |
| Monthly Cost (avg) | $50-100 (for 500 transactions) |

**Example Costs:**
- 500 users, avg 2 transactions/month = ~$50-75/month

---

#### Stripe (For International)
| Feature | Pricing |
|---------|---------|
| Transaction Fee | 2.9% + $0.30 per transaction |
| Subscription | 2.9% + $0.30 |
| ACH Transfer | $0.80 per transaction |
| Monthly Cost (avg) | $75-150 (for 500 transactions) |

---

### C. EMAIL SERVICE

#### SendGrid (RECOMMENDED) ⭐
| Feature | Pricing |
|---------|---------|
| Free Tier | 100 emails/day (forever free) |
| Paid Tier | $14.95/month (40,000 emails) |
| APIs | Free (Web API, SMTP) |
| Templates | Built-in |
| Analytics | Included |

**Use for:** Appointment reminders, password resets, notifications

**Example Costs:**
- 500 users, 2 emails/user/month = 1,000 emails/month = **FREE tier**

---

#### AWS SES (For bulk)
| Feature | Pricing |
|---------|---------|
| Price per email | $0.10 per 1,000 emails (first 62k free/month) |
| Dedicated IP | $24.95/month |
| Setup | More complex |

**Example Costs:**
- 500 users, 5 emails/user/month = ~2,500 emails/month = **FREE tier**

---

### D. CLOUD STORAGE

#### Cloudinary (RECOMMENDED) ⭐
| Feature | Pricing |
|---------|---------|
| Free Tier | 25 GB storage, 25 GB bandwidth |
| Paid Tier | $99/month (1 TB) |
| Image Optimization | Automatic |
| Video Storage | $0.15 per GB (paid tier) |
| Transformations | Unlimited |

**Use for:** Profile pictures, documents, medical records

**Example Costs:**
- 500 users, 10 MB each = 5 GB total = **FREE tier**

---

#### AWS S3
| Feature | Pricing |
|---------|---------|
| Storage | $0.023 per GB/month |
| Data Transfer Out | $0.09 per GB |
| PUT/COPY Requests | $0.005 per 1,000 |
| GET Requests | $0.0004 per 1,000 |

**Example Costs:**
- 5 GB storage = ~$0.12/month
- 100 GB download = ~$9/month
- **Total: ~$10-15/month**

---

### E. SMS MESSAGING (Optional)

#### Twilio SMS
| Feature | Pricing |
|---------|---------|
| Incoming SMS | $0.0075 per message |
| Outgoing SMS | $0.0075 per message (US) |
| Phone Number | $1.00 per month |
| Bulk SMS | Volume discounts available |

**Use for:** OTP, appointment reminders, urgent alerts

**Example Costs:**
- 500 users, 2 SMS/month each = 1,000 SMS = ~$7.50/month

---

#### AWS SNS
| Feature | Pricing |
|---------|---------|
| SMS Cost | $0.00645 per SMS (US) |
| Free Tier | 100 SMS/month free |
| Batch Discounts | Available |

---

### F. PUSH NOTIFICATIONS

#### Firebase Cloud Messaging (RECOMMENDED) ✅
| Feature | Pricing |
|---------|---------|
| Sending | FREE (unlimited) |
| Receiving | FREE (unlimited) |
| Setup | Easy |
| Analytics | Built-in |

**Use for:** Appointment reminders, chat notifications, alerts

**Example Costs:** **$0/month** ✅

---

#### OneSignal (Alternative)
| Feature | Pricing |
|---------|---------|
| Free Tier | 30,000 push notifications/month |
| Paid Tier | $99/month (unlimited) |
| Segmentation | Included |
| A/B Testing | Included |

**Example Costs:** **FREE tier** (for 500 users)

---

### G. AI/ML SERVICES (Optional - Sentiment Analysis, Chatbots)

#### OpenAI API (For mental health chatbot)
| Feature | Pricing |
|---------|---------|
| GPT-4 | $0.03 per 1K tokens (input) |
| GPT-4 | $0.06 per 1K tokens (output) |
| GPT-3.5 | $0.0005 per 1K tokens (input) |
| GPT-3.5 | $0.0015 per 1K tokens (output) |

**Example Costs:**
- 500 users, 1 chatbot interaction/day = 500K tokens/month
- GPT-3.5: ~$0.50/month
- GPT-4: ~$50-100/month

---

#### Google Cloud AI (Alternative)
| Feature | Pricing |
|---------|---------|
| Text Analysis | $1-2 per 1,000 requests |
| Sentiment Analysis | Free (basic) |
| Custom ML | $5-10 per 1,000 requests |

---

### H. MONITORING & LOGGING (Optional)

#### Sentry (Error Tracking - RECOMMENDED)
| Feature | Pricing |
|---------|---------|
| Free Tier | 5,000 events/month |
| Paid Tier | $29/month (10,000 events) |
| Performance Monitoring | Included |
| Source Maps | Included |

**Example Costs:** **FREE tier** (ideal for start-up)

---

#### DataDog (Full Monitoring)
| Feature | Pricing |
|---------|---------|
| APM | $31 per host/month |
| Logs | $0.10 per GB |
| Infrastructure | $15 per host/month |

**Not recommended** for early-stage projects

---

### I. ANALYTICS (Optional)

#### Google Analytics 4 (RECOMMENDED) ✅
| Feature | Pricing |
|---------|---------|
| Tracking | FREE (unlimited) |
| API Access | FREE |
| Custom Events | FREE (unlimited) |

**Example Costs:** **$0/month** ✅

---

#### Mixpanel (Advanced)
| Feature | Pricing |
|---------|---------|
| Paid Plans | Start at $999/month |
| Free Tier | Limited (1,000 users) |

---

### SUMMARY: RECOMMENDED STACK

| Service | Purpose | Pricing | Status |
|---------|---------|---------|--------|
| **Zego Cloud** | Video Calls | $80-100/month | ⭐ Best for quality |
| **Razorpay** | Payments | $50-100/month | ✅ Currently using |
| **SendGrid** | Email | $0/month (free tier) | ✅ Free included |
| **Cloudinary** | Storage | $0/month (free tier) | ✅ Free included |
| **Firebase** | Push Notifications | $0/month | ✅ Free! |
| **Google Analytics** | Analytics | $0/month | ✅ Free! |
| **Sentry** | Error Tracking | $0/month (free tier) | ✅ Free included |
| **Total 3rd Party** | **Monthly** | **$130-200/month** | ✅ Scalable |

---

## 11. ESTIMATED COSTS (Monthly)

| Item | Cost | Notes |
|------|------|-------|
| **Infrastructure** | | |
| Hostinger VPS (4 vCores, 8GB RAM) | $8-10 | Recommended |
| Domain Name | $3-5 | If new |
| SSL Certificate | $0 | Free with Certbot |
| **Third-Party APIs** | | |
| Video/Audio Calling (Zego) | $80-100 | 5k-10k min calls |
| Payment Processing (Razorpay) | $50-100 | Per transaction volume |
| Email Service | $0 | SendGrid free tier |
| Push Notifications | $0 | Firebase free |
| Cloud Storage | $0 | Cloudinary free tier |
| Analytics | $0 | Google Analytics free |
| Error Tracking | $0 | Sentry free tier |
| **Optional Add-ons** | | |
| SMS Messaging | $5-20 | If enabled |
| AI Chatbot | $0-100 | Optional, GPT-3.5 cheap |
| Advanced Monitoring | $0-50 | Optional |
| **TOTAL MONTHLY** | **$146-235** | All-inclusive estimate |

---

### COST OPTIMIZATION TIPS

1. **Start with Free Tiers**
   - SendGrid (100 emails/day free)
   - Cloudinary (25 GB free)
   - Firebase (unlimited free)
   - Sentry (5k events/month free)

2. **Use Volume Discounts**
   - Zego: Lower rates at 100k+ minutes
   - Razorpay: Lower fees at higher volumes
   - AWS: Reserved instances (31% savings)

3. **Optimize API Usage**
   - Cache video call tokens
   - Batch email sends
   - Compress images before upload
   - Archive old logs

4. **Monitor Costs**
   - Set billing alerts in all services
   - Monthly cost audits
   - Identify unused services

---

---

## 12. DEPLOYMENT CHECKLIST

- [ ] VPS purchased and SSH access configured
- [ ] Ubuntu/Debian OS installed
- [ ] All dependencies installed
- [ ] PostgreSQL database created
- [ ] Backend code deployed
- [ ] Frontend built and deployed
- [ ] Nginx configured
- [ ] SSL certificate installed
- [ ] Firewall configured
- [ ] Backup script created
- [ ] Domain DNS pointed to VPS
- [ ] Health checks working
- [ ] Logging configured

---

## 13. MONITORING COMMANDS

```bash
# Check backend status
sudo supervisorctl status

# Check Nginx
sudo systemctl status nginx

# Check PostgreSQL
sudo -u postgres psql -c "SELECT version();"

# Check Redis
redis-cli ping

# Monitor real-time
htop

# Check open ports
sudo netstat -tulpn | grep LISTEN

# Check disk usage
df -h

# Check memory usage
free -h
```

---

## SUPPORT & TROUBLESHOOTING

For issues:
1. Check logs: `tail -f /home/appuser/logs/*.log`
2. Check service status: `sudo supervisorctl status`
3. Check Nginx: `sudo nginx -t && sudo systemctl reload nginx`
4. Restart services: `sudo systemctl restart nginx`
5. Check connectivity: `curl http://localhost:8000/api/health`

