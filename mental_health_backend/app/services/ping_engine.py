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
    """Delegates to the single authoritative Redis-locked session finalizer."""
    from app.services.live_session_routes import finalize_session_authoritatively
    await finalize_session_authoritatively(session_id=session_id, reason=reason)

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
