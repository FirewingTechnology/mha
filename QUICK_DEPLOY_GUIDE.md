# 🚀 Quick Deploy & Test Guide

## 1️⃣ WHAT WAS FIXED
- ✅ Added OPTIONS method to CORS configuration
- ✅ Improved rate limiter with skip_on_failure
- ✅ Added SlowAPI middleware
- ✅ Web app login/registration now works

## 2️⃣ DEPLOY NOW

### Option A: Hostinger VPS / Self-Hosted
```bash
cd /path/to/mental_health_backend
git pull origin main
sudo supervisorctl restart mental_health_backend
# Wait 5 seconds
tail -20 logs/backend.log  # Check for errors
```

### Option B: Render (Automatic)
```bash
git add app/main.py app/utils/rate_limiter.py
git commit -m "Fix: CORS OPTIONS method and rate limiter"
git push origin main
# Render auto-redeploys in 2-3 minutes
```

### Option C: Docker
```bash
docker-compose restart backend
# Or rebuild if needed:
docker-compose up -d --build backend
```

## 3️⃣ QUICK TEST (60 seconds)

### Copy & Paste This:
```bash
# Test CORS Preflight
echo "Testing CORS Preflight..."
curl -X OPTIONS http://localhost:8000/api/login \
  -H "Origin: http://localhost:3000" \
  -w "\nStatus: %{http_code}\n"

# Expected: 200 (not 400)
```

### If Status = 200 ✅
Continue to step 4

### If Status = 400 ❌
Run: `sudo supervisorctl restart mental_health_backend` and retry

## 4️⃣ TEST LOGIN

```bash
curl -X POST http://localhost:8000/api/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "w@gmail.com",
    "password": "123456",
    "role": "user"
  }'

# Should get: 200 with accessToken
# Or: 401 if wrong password (expected)
# Not: 400 or CORS error
```

## 5️⃣ TEST IN BROWSER

1. Open web app: https://your-frontend.com
2. Try to login
3. Open DevTools: F12
4. Go to Network tab
5. Try login again
6. Look for:
   - **OPTIONS /api/login** → Status **200** ✅
   - **POST /api/login** → Status **200** ✅

If you see this, **you're done!** 🎉

## 6️⃣ IF STILL NOT WORKING

### Check #1: Is backend running?
```bash
curl http://localhost:8000/docs
# Should load Swagger docs, not connection error
```

### Check #2: Are changes deployed?
```bash
grep "OPTIONS" /path/to/app/main.py
# Should show: allow_methods=[..., "OPTIONS"]
```

### Check #3: Check logs
```bash
tail -50 /path/to/logs/backend.log
# Look for error messages
```

### Check #4: Test with better debugging
```bash
curl -v http://localhost:8000/api/login \
  -X OPTIONS \
  -H "Origin: http://localhost:3000" \
  -H "Access-Control-Request-Method: POST"

# Look for response headers
```

## 7️⃣ FILES THAT CHANGED

```
✏️  app/main.py
    - allow_methods: added "OPTIONS"
    - allow_headers: added "Accept"
    - added expose_headers
    - added SlowAPIMiddleware

✏️  app/utils/rate_limiter.py
    - added skip_on_failure=True

✨ NEW: CORS_FIX_REPORT.md (detailed report)
✨ NEW: test_auth.sh (testing script)
```

## 8️⃣ ROLLBACK (if needed)

```bash
git revert HEAD
git push
# Service auto-redeploys
```

## 9️⃣ SUCCESS INDICATORS ✅

- [ ] OPTIONS returns 200
- [ ] Login works in web app
- [ ] Registration works in web app
- [ ] No CORS errors in console
- [ ] Mobile app still works
- [ ] No increased errors in logs

## 🔟 NEXT

1. ✅ Deploy (2 min)
2. ✅ Test CORS (1 min)
3. ✅ Test Login (1 min)
4. ✅ Test in Browser (2 min)
5. ✅ Monitor logs (5 min)

**Total Time: ~10 minutes**

---

## QUICK REFERENCE

| What | Command | Expected Result |
|------|---------|-----------------|
| Test CORS | `curl -X OPTIONS localhost:8000/api/login` | Status 200 |
| Test Login | `curl -X POST localhost:8000/api/login -d {...}` | Status 200 |
| Test Register | `curl -X OPTIONS localhost:8000/api/register` | Status 200 |
| Restart Backend | `supervisorctl restart mental_health_backend` | No errors |
| Check Logs | `tail -f logs/backend.log` | No ERROR lines |

---

## 📞 HELP

If stuck:
1. Run: `bash test_auth.sh http://localhost:8000`
2. Check: `tail -100 logs/backend.log`
3. Ask: Include output from both above

