# NIVARA — PHASE DB-1: REDIS CACHING & REAL-TIME ARCHITECTURE
**Platform:** NIVARA Real-Time Coordination & Transient Data Subsystem  
**Repository:** `D:\mha\mha\`  
**Target Architecture:** Redis 7+ (Standalone / Sentinel / Cluster)  
**Assessment Date:** 19 November 2026  
**Auditor Roles:** Senior Distributed Systems Engineer & Real-Time Architect  

---

## 1. Executive Summary

This specification establishes the strict architectural boundaries and operational responsibilities of the **Redis** layer within the NIVARA platform.

### Core Architecture Rule:
> [!IMPORTANT]
> **Redis is strictly an ephemeral acceleration, distributed coordination, and real-time Pub/Sub layer.**
> Redis MUST NEVER be used as the authoritative or sole storage layer for financial ledgers, user balances, payment transactions, consultation records, or durable chat messages. If the Redis server crashes or restarts, zero clinical or financial data is lost, and the platform re-hydrates state automatically from PostgreSQL and MongoDB.

---

## 2. Key Namespaces & Data Structure Specifications

All Redis keys must follow a standardized, colon-delimited namespace hierarchy:

| Namespace Pattern | Data Structure | TTL | Purpose | Authoritative Fallback |
|:---|:---|:---:|:---|:---|
| `sio:channel:*` | Pub/Sub Channels | N/A | Socket.IO cross-worker message broadcasting | In-memory fallback (single worker) |
| `presence:user:{id}` | String / Hash | 90 sec | Real-time provider & patient online presence | PostgreSQL `professionals.live_status` |
| `heartbeat:session:{id}` | Hash (`userId` -> timestamp) | 60 sec | Consultation active connection pulse | MongoDB / PG `consultation_sessions.last_heartbeat` |
| `cache:prof:discovery` | String (JSON) | 60 sec | Cached list of online/approved providers | PostgreSQL `professionals` query |
| `cache:rates:{prof_id}` | Hash | 300 sec | Cached consultation rates per minute | PostgreSQL `professional_rates` |
| `lock:wallet:{user_id}` | String (UUID token) | 10 sec | Distributed lock during balance mutations | PostgreSQL row lock (`SELECT FOR UPDATE`) |
| `lock:session:end:{id}` | String (UUID token) | 10 sec | Distributed lock during session finalization | PostgreSQL compare-and-swap |
| `ratelimit:{ip}:{path}` | Sorted Set (ZSET) | 60 sec | Sliding-window API rate limiting (SlowAPI) | In-memory limiter |
| `alerts:events:{type}` | Sorted Set (ZSET) | 120 sec | Sliding-window anomaly event counter | Local structured logs |
| `alerts:cooldown:{type}` | String ("1") | 300 sec | Suppresses duplicate alert webhook storms | None (cooldown expires naturally) |

---

## 3. Real-Time WebSocket Pub/Sub Architecture

```
                       User A (Patient)                       User B (Provider)
                              │                                      │
                              ▼                                      ▼
                      ┌───────────────┐                      ┌───────────────┐
                      │ Render App    │                      │ Render App    │
                      │ Worker 1      │                      │ Worker 2      │
                      └───────┬───────┘                      └───────┬───────┘
                              │                                      │
                              ▼ (PUBLISH)                            ▲ (SUBSCRIBE)
                     ┌────────────────────────────────────────────────────────┐
                     │              REDIS PUB/SUB ADAPTER                     │
                     │          (REDIS_SOCKETIO_URL: DB 1)                    │
                     │          socketio.AsyncRedisManager                    │
                     └────────────────────────────────────────────────────────┘
```

### 3.1 Multi-Worker Concurrency
1. In `app/services/chat_routes.py`:
   `client_mgr = socketio.AsyncRedisManager(RedisClient.get_socketio_url())`
2. When Patient on Worker 1 sends a message to room `session:123`, Worker 1 publishes the event to Redis.
3. Worker 2 receives the Redis Pub/Sub notification and transmits the packet to Provider's open WebSocket connection.
4. **Durable Persistence:** Before emitting, Worker 1 writes the canonical message to MongoDB `chats` collection. The message ID and timestamp are generated authoritatively by the server.

---

## 4. Distributed Locking & Race Condition Defense

Redis locks provide fast optimistic concurrency control before database transactions are engaged:
```python
async def with_redis_lock(lock_key: str, timeout: int = 10):
    redis = await redis_manager.get_client()
    lock = redis.lock(lock_key, timeout=timeout, blocking_timeout=5)
    try:
        acquired = await lock.acquire()
        if not acquired:
            raise ConcurrencyException("Could not acquire lock; operation in progress")
        yield
    finally:
        if await lock.owned():
            await lock.release()
```
- **Fail-Safe Fallback:** If Redis is temporarily unreachable, `redis_manager.is_healthy()` returns `False`. The backend logs a warning and proceeds directly to PostgreSQL row-level locks (`SELECT ... FOR UPDATE`), ensuring business operations never halt due to a Redis failure.

---

## 5. Cold Restart & Reconnection Behavior

If the Redis staging instance is rebooted or experiences an outage:

1. **Active Consultations:**
   - Active calls rely on ZegoCloud WebRTC peer streams which run on external media servers. A Redis blip does not terminate voice or video streams.
   - When the reverse timer ticks, if Redis is down, the tick function falls back to querying PostgreSQL `wallets.balance_paise`.
2. **Chat History & Reconnect Recovery:**
   - When a mobile client reconnects after network loss, it calls `GET /api/chat/history?session_id=...&last_message_id=...`.
   - The query reads directly from MongoDB `chats` (indexed on `(session_id, server_timestamp)`), retrieving all missed messages.
3. **Presence Re-hydration:**
   - Presence keys (`presence:user:*`) expire within 90 seconds.
   - As active clients send their routine 25-second WebSocket ping packets, Redis presence keys are re-populated automatically.
