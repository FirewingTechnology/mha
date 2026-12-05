# 12 — Performance & Reliability Audit

**Audit Date:** 2026-12-05

---

## 1. Measured Staging Latencies (Single-Thread HTTPS Probes)

- `GET /health` (initial TLS): `1610.2 ms`
- Authenticated API endpoints (`/api/admin/metrics/overview`, `/audit-logs`, `/founder-os/metrics`, `/professionals/psychiatrist`, `/users`): `218.5 ms – 408.4 ms`
- Website SSR (`/` and `/experts`): `646.5 ms` and `487.3 ms`
- Admin static SPA (`/`): `1699.3 ms` (initial TLS)

---

## 2. Bundle Size & Runtime Reliability Findings

1. **[Medium] Oversized Admin JS Bundle (`mental_health_admin`):** `dist/assets/index-ao8KZX8j.js` is `2,151.09 kB` (`663.70 kB` gzip) because all 27 pages + Recharts + ECharts are eagerly bundled without `React.lazy` route code-splitting.
2. **[High] Sync Blocking in Async FastAPI Handlers (`mental_health_backend`):** `GeminiProvider.generate_completion` (`llm_manager.py:43`) and `analyze_assessment` (`llm_service.py:60`) perform blocking network calls inside `async def`, stalling the Uvicorn worker event loop under load.
3. **[High] Outbox Crash Recovery Gap (`outbox_manager.py:117-179`):** Events claimed as `PROCESSING` are never re-claimed after a worker crash/restart.
4. **[Medium] In-Memory Rate Limiter (`rate_limiter.py:12-14`):** Multi-worker Uvicorn (`--workers 2`) does not share rate-limit counters without Redis storage.
5. **[Medium] Unoptimized Website Images (`nivara_web`):** 22+ raw `<img>` tags instead of `next/image`, increasing LCP.
6. **[Low] Missing `dispose()` in Flutter (`OnboardingScreen`, `AIJournalScreen`):** Minor controller leaks.
