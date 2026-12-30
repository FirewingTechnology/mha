import asyncio
from datetime import datetime, timezone
import uuid
import os

from app.database.mongo import db
from app.database.redis_client import redis_manager
from bson import ObjectId

# Roles map
ROLE_COLLECTION_MAP = {
    "counselor": "counselors",
    "psychiatrist": "psychiatrists",
    "doctor": "doctors",
    "mentor": "mentors",
    "business_coach": "business_coaches",
    "buddy": "buddies",
}

async def terminate_session(session_id: str, reason: str):
    """Terminates a session atomically, triggers settlement and socket events."""
    query = {"_id": ObjectId(session_id)} if ObjectId.is_valid(session_id) else {"$or": [{"sessionId": session_id}, {"requestId": session_id}]}
    terminal_statuses = ("completed", "ended", "rejected", "expired", "terminated", "COMPLETED", "TERMINATED", "CANCELLED", "FAILED")
    doc = await db["live_sessions"].find_one(query)
    if not doc or doc.get("status") in terminal_statuses:
        return

    from app.services.chat_routes import sio, presence
    # Calculate duration & cost before atomically claiming terminal transition
    now = datetime.now(timezone.utc)
    start_time = doc.get("billingStartedAt") or doc.get("acceptedAt") or doc.get("startTime") or now
    if start_time.tzinfo is None:
        start_time = start_time.replace(tzinfo=timezone.utc)
        
    duration_sec = int((now - start_time).total_seconds()) if doc.get("status") in ("active", "reconnecting") else 0
    duration_min = max(1, duration_sec // 60) if duration_sec > 0 else 0
    rate = float(doc.get("ratePerMinute", 0))
    total_cost = round(duration_min * rate, 2) if doc.get("status") in ("active", "reconnecting") else 0.0
    
    # Atomically claim termination so concurrent callers cannot double-settle or double-credit
    claimed = await db["live_sessions"].find_one_and_update(
        {"_id": doc["_id"], "status": {"$nin": list(terminal_statuses)}},
        {"$set": {
            "status": "completed",
            "terminationReason": reason,
            "endTime": now,
            "durationMinutes": duration_min,
            "durationSec": duration_sec,
            "totalCost": total_cost,
        }}
    )
    if not claimed:
        return

    # Free expert and reset status to online
    expert_id = str(doc.get("expertId", ""))
    expert_coll = ROLE_COLLECTION_MAP.get(doc.get("expertRole", "counselors"), "counselors")
    if expert_id:
        await presence.set_status(expert_id, "online")
        try:
            await db[expert_coll].update_one(
                {"$or": [{"_id": ObjectId(expert_id)}, {"_id": expert_id}, {"userId": expert_id}]},
                {"$set": {"liveStatus": "online", "status": "online", "availability": "online"}, "$inc": {"queueCount": -1}}
            )
        except Exception:
            pass

    # Pop Queue
    if expert_id:
        try:
            redis = await redis_manager.get_client()
            if redis:
                queue_key = f"queue:{expert_id}"
                next_user = await redis.zpopmin(queue_key)
                if next_user:
                    user_id = next_user[0][0].decode("utf-8") if isinstance(next_user[0][0], bytes) else str(next_user[0][0])
                    await sio.emit("queue.updated", {"status": "your_turn"}, room=f"user:{user_id}")
        except Exception:
            pass

    # Emit termination event
    ended_payload = {
        "sessionId": session_id,
        "session_id": session_id,
        "reason": reason,
        "durationMinutes": duration_min,
        "durationSec": duration_sec,
        "totalCost": total_cost,
    }
    await sio.emit("session.ended", ended_payload, room=f"user:{doc['userId']}")
    await sio.emit("session.ended", ended_payload, room=f"user:{expert_id}")

    # Settle wallet hold
    from app.services.wallet_service import commit_wallet_hold, release_wallet_hold, update_wallet_balance
    if doc.get("walletHoldId"):
        if total_cost > 0:
            await commit_wallet_hold(doc["walletHoldId"], total_cost, f"Session with {expert_id} ended")
        else:
            await release_wallet_hold(doc["walletHoldId"], f"Session ended without charge: {reason}")
        
    # Credit expert using canonical 85/15 integer-paise split
    gross_paise = int(round(max(0.0, float(total_cost)) * 100))
    platform_paise = (gross_paise * 15) // 100
    expert_paise = gross_paise - platform_paise
    expert_credit = expert_paise / 100.0
    if expert_credit > 0:
        await update_wallet_balance(expert_id, expert_credit, reason="Session Earnings", emit_socket_event=True)

    # Settlement Record for AI Summary
    settlement_id = ObjectId()
    await db["live_sessions"].update_one(
        {"_id": doc["_id"]},
        {"$set": {"settlementId": str(settlement_id)}}
    )
    
    # Trigger AI summary background task
    try:
        from app.services.ai_consultation_routes import generate_post_session_summary_task
        import asyncio
        asyncio.create_task(generate_post_session_summary_task(session_id, expert_id, doc["userId"]))
    except Exception:
        pass

async def check_sessions():
    """Runs every 30 seconds to validate active sessions."""
    redis = await redis_manager.get_client()
    from app.services.chat_routes import sio
    from app.services.wallet_service import get_wallet_balance, release_wallet_hold
    
    cursor = db["live_sessions"].find({"status": {"$in": ["initiated", "waiting_for_expert", "active", "reconnecting"]}})
    async for session in cursor:
        session_id = session.get("sessionId") or str(session["_id"])
        raw_oid_str = str(session["_id"])
        user_id = session.get("userId")
        expert_id = session.get("expertId")
        
        if session["status"] in ("initiated", "waiting_for_expert"):
            now_dt = datetime.now(timezone.utc)
            start_time = session.get("startTime", now_dt)
            if start_time.tzinfo is None:
                start_time = start_time.replace(tzinfo=timezone.utc)
            if (now_dt - start_time).total_seconds() > 35:
                # Expire session request & refund hold
                await db["live_sessions"].update_one(
                    {"_id": session["_id"]},
                    {"$set": {"status": "expired", "endTime": now_dt}}
                )
                if session.get("walletHoldId"):
                    await release_wallet_hold(session["walletHoldId"], "Expert Request Timeout")
                await sio.emit("session.ended", {"sessionId": session_id, "reason": "expired"}, room=f"user:{user_id}")
                await sio.emit("session.expired", {"sessionId": session_id, "reason": "Expert could not respond in time."}, room=f"user:{user_id}")
            continue
        
        # Check heartbeats (prefer canonical sessionId, fall back to _id string)
        now_ts = datetime.now(timezone.utc).timestamp()
        user_hb = now_ts
        expert_hb = now_ts
        if redis:
            try:
                user_hb_str = await redis.hget(f"heartbeat:{session_id}", user_id) or await redis.hget(f"heartbeat:{raw_oid_str}", user_id)
                expert_hb_str = await redis.hget(f"heartbeat:{session_id}", expert_id) or await redis.hget(f"heartbeat:{raw_oid_str}", expert_id)
                user_hb = float(user_hb_str) if user_hb_str else now_ts
                expert_hb = float(expert_hb_str) if expert_hb_str else now_ts
            except Exception:
                user_hb = now_ts
                expert_hb = now_ts

        missed_user = (now_ts - user_hb) / 15
        missed_expert = (now_ts - expert_hb) / 15
        
        if missed_user >= 4 or missed_expert >= 4:
            await terminate_session(session_id, "network_timeout")
            continue
            
        if missed_user >= 2 or missed_expert >= 2:
            if session["status"] != "reconnecting":
                await db["live_sessions"].update_one({"_id": ObjectId(session_id)}, {"$set": {"status": "reconnecting"}})
                await sio.emit("session.reconnecting", {"sessionId": session_id}, room=f"user:{user_id}")
                await sio.emit("session.reconnecting", {"sessionId": session_id}, room=f"user:{expert_id}")
        else:
            if session["status"] == "reconnecting":
                await db["live_sessions"].update_one({"_id": ObjectId(session_id)}, {"$set": {"status": "active"}})
                await sio.emit("session.resumed", {"sessionId": session_id}, room=f"user:{user_id}")
                await sio.emit("session.resumed", {"sessionId": session_id}, room=f"user:{expert_id}")
        
        # Check wallet sufficient
        if session["status"] == "active":
            start_time = session.get("billingStartedAt") or session.get("startTime", datetime.now(timezone.utc))
            if start_time.tzinfo is None:
                start_time = start_time.replace(tzinfo=timezone.utc)
            duration_min = max(1, (now_ts - start_time.timestamp()) / 60)
            rate = float(session.get("ratePerMinute", 0))
            current_cost = duration_min * rate
            reserved = float(session.get("reservedAmount", 0))
            
            balance = await get_wallet_balance(user_id)
            if current_cost >= reserved and balance < rate:
                await terminate_session(session_id, "wallet_exhausted")
            elif balance < rate * 2 or (reserved - current_cost) < rate * 2:
                mins_remaining = max(1, int(balance // rate)) if rate > 0 else 5
                await sio.emit("wallet.low", {
                    "sessionId": session_id,
                    "remainingBalance": balance,
                    "remaining_balance": balance,
                    "estimatedMinutesRemaining": mins_remaining,
                    "estimated_minutes_remaining": mins_remaining,
                    "message": f"Your wallet balance is low (approx {mins_remaining} mins remaining). Please recharge."
                }, room=f"user:{user_id}")
                await sio.emit("wallet.updated", {"balance": balance}, room=f"user:{user_id}")

async def ping_loop():
    while True:
        try:
            await check_sessions()
        except Exception as e:
            print(f"Ping Engine Error: {e}")
        await asyncio.sleep(30)
