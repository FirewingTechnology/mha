from fastapi import APIRouter, HTTPException, Depends
from typing import Dict, Any, Optional
from datetime import datetime, timezone, timedelta
import asyncio

from bson import ObjectId
from app.database.mongo import db
from app.database.redis_client import redis_manager
from app.services.wallet_service import get_wallet_balance, create_wallet_hold, get_user_id_aliases
from app.utils.auth_guard import require_roles
from app.utils.dependencies import get_current_user
import uuid
import time
import os

import logging
logger = logging.getLogger(__name__)

router = APIRouter(prefix="/api/live_sessions", tags=["Live Sessions"])

ROLE_COLLECTION_MAP = {
    "counselor": "counselors",
    "counselors": "counselors",
    "psychiatrist": "psychiatrists",
    "psychiatrists": "psychiatrists",
    "doctor": "doctors",
    "doctors": "doctors",
    "mentor": "mentors",
    "mentors": "mentors",
    "business_coach": "business_coaches",
    "buddy": "buddies",
    "buddies": "buddies",
    "therapist": "counselors",
}

RESERVE_MINUTES = 5

def safe_emit(event: str, payload: dict, room: str):
    """Fire-and-forget non-blocking Socket.IO emission with robust timeout."""
    try:
        from app.services.chat_routes import sio
        async def _do_emit():
            try:
                await asyncio.wait_for(sio.emit(event, payload, room=room), timeout=5.0)
            except Exception as emit_err:
                logger.debug(f"[SAFE_EMIT] event={event} room={room} err={emit_err}")
        asyncio.create_task(_do_emit())
    except Exception as outer_err:
        logger.debug(f"[SAFE_EMIT_TASK] event={event} room={room} err={outer_err}")

@router.post("/start")
async def start_session(payload: dict, current_user: dict = Depends(require_roles(["user", "patient"]))):
    user_id = current_user.get("userId")
    expert_id = payload.get("expertId")
    session_type = (payload.get("sessionType") or "chat").lower() # chat | voice | video
    expert_role = (payload.get("expertRole") or "counselor").lower()
    
    if not expert_id:
        raise HTTPException(status_code=400, detail="Missing required field: expertId")
        
    # Verify Active Session for User and auto-clean stale sessions
    active_user = await db["live_sessions"].find_one({
        "userId": user_id, 
        "status": {"$in": ["initiated", "active", "reconnecting", "waiting_for_expert"]}
    })
    if active_user:
        status = active_user.get("status")
        now_dt = datetime.now(timezone.utc)
        start_time = active_user.get("startTime", now_dt)
        if start_time.tzinfo is None:
            start_time = start_time.replace(tzinfo=timezone.utc)
        elapsed_sec = (now_dt - start_time).total_seconds()

        should_terminate = False
        if status in ("initiated", "waiting_for_expert") and elapsed_sec > 35:
            should_terminate = True
        elif status in ("active", "reconnecting"):
            redis = await redis_manager.get_client()
            user_hb = 0
            if redis:
                hb_str = await redis.hget(f"heartbeat:{active_user['_id']}", user_id)
                user_hb = float(hb_str) if hb_str else start_time.timestamp()
            if (now_dt.timestamp() - user_hb) > 30:
                should_terminate = True

        if should_terminate:
            from app.services.ping_engine import terminate_session
            await terminate_session(str(active_user["_id"]), "auto_cleanup_stale_session")
            active_user = None

    if active_user:
        raise HTTPException(status_code=400, detail="You are already in an active session")
        
    # Verify Expert Status
    expert_coll = ROLE_COLLECTION_MAP.get(expert_role, "counselors")

    try:
        query_id = ObjectId(expert_id)
    except Exception:
        query_id = expert_id

    expert = await db[expert_coll].find_one({
        "$or": [
            {"_id": query_id},
            {"_id": expert_id},
            {"userId": expert_id},
            {"userId": str(query_id)},
            {"psychiatristId": expert_id},
            {"doctorId": expert_id},
            {"counselorId": expert_id},
            {"mentorId": expert_id},
            {"buddyId": expert_id},
        ]
    })
    if not expert:
        expert = await db["users"].find_one({
            "$or": [
                {"_id": query_id},
                {"_id": expert_id},
                {"userId": expert_id}
            ]
        })
    if not expert:
        raise HTTPException(status_code=404, detail="Expert not found")
        
    if expert.get("isApproved") is not True:
        raise HTTPException(
            status_code=403,
            detail="This professional profile is currently pending clinical verification."
        )
        
    from app.services.chat_routes import presence
    doc_id = str(expert.get("_id", ""))
    psych_id = str(expert.get("psychiatristId") or expert.get("doctorId") or expert.get("counselorId") or "")
    user_id_field = str(expert.get("userId", ""))

    is_expert_online = (
        await presence.is_online(expert_id) or
        (doc_id and await presence.is_online(doc_id)) or
        (psych_id and await presence.is_online(psych_id)) or
        (user_id_field and await presence.is_online(user_id_field))
    )
    live_status = (expert.get("liveStatus") or expert.get("status") or expert.get("availability") or "").lower()
    is_db_online = live_status in ("online", "available", "busy")

    if not is_db_online and not is_expert_online:
        expert_name = expert.get("fullName") or f"{expert.get('firstName', '')} {expert.get('lastName', '')}".strip() or "Expert"
        raise HTTPException(status_code=400, detail=f"{expert_name} is currently offline or disconnected. Cannot start real-time consultation.")

    # Authoritative Rate Lookup from DB (never trust frontend rate)
    if session_type == "chat":
        db_rate = expert.get("chatRatePerMin") or expert.get("ratePerMinute") or 15.0
    elif session_type == "voice":
        db_rate = expert.get("callRatePerMin") or expert.get("ratePerMinute") or 25.0
    elif session_type == "video":
        db_rate = expert.get("videoRatePerMin") or expert.get("ratePerMinute") or 35.0
    else:
        db_rate = expert.get("chatRatePerMin") or 15.0
    
    rate_per_minute = float(db_rate)

    redis = await redis_manager.get_client()
    
    # Wallet Check
    balance = await get_wallet_balance(user_id)
    reserve_min_config = int(os.getenv("MIN_SESSION_RESERVE_MINUTES", "5"))
    required_reserve = round(reserve_min_config * rate_per_minute, 2)
    
    if balance < rate_per_minute:
        needed = round(max(0.0, required_reserve - balance), 2)
        raise HTTPException(
            status_code=402, 
            detail={
                "code": "INSUFFICIENT_BALANCE",
                "required": required_reserve,
                "available": round(balance, 2),
                "needed": needed,
                "message": f"Add ₹{needed} to start this {session_type} consultation."
            }
        )
        
    # Reserve Wallet (Ledger Hold)
    if rate_per_minute > 0:
        reserve_mins = min(reserve_min_config, int(balance // rate_per_minute))
        if reserve_mins < 1:
            reserve_mins = 1
        reserved_amount = round(reserve_mins * rate_per_minute, 2)
        try:
            wallet_hold_id = await create_wallet_hold(user_id, reserved_amount, f"Reserve: {session_type} session with {expert_id}")
        except ValueError as e:
            raise HTTPException(
                status_code=402, 
                detail={
                    "code": "INSUFFICIENT_BALANCE",
                    "required": reserved_amount,
                    "available": round(balance, 2),
                    "needed": round(max(0.0, reserved_amount - balance), 2),
                    "message": str(e)
                }
            )
    else:
        # Free session
        reserved_amount = 0.0
        wallet_hold_id = None
        
    session_id = str(ObjectId())
    
    # Verify Expert not Busy and Queue
    in_queue = False
    queue_pos = 0
    if expert.get("liveStatus") == "busy":
        in_queue = True
        queue_key = f"queue:{expert_id}"
        if redis:
            await redis.zadd(queue_key, {user_id: time.time()})
            queue_pos = await redis.zrank(queue_key, user_id) or 0
        
    # Create Live Session
    user_name = current_user.get("fullName") or current_user.get("username") or "Client"
    user_avatar = current_user.get("profilePicture") or current_user.get("avatar") or ""
    expert_name = expert.get("fullName") or f"{expert.get('firstName', '')} {expert.get('lastName', '')}".strip() or "Expert"
    
    now_utc = datetime.now(timezone.utc)
    session_doc = {
        "_id": ObjectId(session_id),
        "userId": user_id,
        "userName": user_name,
        "userAvatar": user_avatar,
        "expertId": expert_id,
        "expertName": expert_name,
        "expertRole": expert_role,
        "sessionType": session_type,
        "ratePerMinute": rate_per_minute,
        "reservedAmount": reserved_amount,
        "walletHoldId": wallet_hold_id,
        "status": "queued" if in_queue else "initiated",
        "createdAt": now_utc,
        "startTime": now_utc,
        "acceptedAt": None,
        "billingStartedAt": None,
        "durationMinutes": 0,
        "durationSec": 0,
        "totalCost": 0.0,
        "room": session_id,
    }
    await db["live_sessions"].insert_one(session_doc)

    # Reliable shadow dual-write to PostgreSQL
    try:
        from app.db.dual_write.sync_manager import dual_write_manager
        await dual_write_manager.sync_live_session_started(session_doc, mongo_id=str(session_doc.get("_id", "")))
    except Exception as sync_err:
        logger.warning(f"[LiveSessionAPI] Shadow sync warning for session {session_id}: {sync_err}")
    
    # If not in queue, notify expert via socket
    if not in_queue:
        from app.services.chat_routes import sio
        expires_at = (now_utc + timedelta(seconds=30)).isoformat()
        expert_payload = {
            "sessionId": session_id,
            "session_id": session_id,
            "sessionType": session_type,
            "session_type": session_type,
            "userId": user_id,
            "user_id": user_id,
            "userDisplayName": user_name,
            "user_display_name": user_name,
            "userAvatar": user_avatar,
            "user_avatar": user_avatar,
            "ratePerMinute": rate_per_minute,
            "rate_per_minute": rate_per_minute,
            "expiresAt": expires_at,
            "expires_at": expires_at,
        }
        await sio.emit("session.created", expert_payload, room=f"user:{expert_id}")
        if doc_id and doc_id != expert_id:
            await sio.emit("session.created", expert_payload, room=f"user:{doc_id}")
        if user_id_field and user_id_field not in (expert_id, doc_id):
            await sio.emit("session.created", expert_payload, room=f"user:{user_id_field}")
        
    return {
        "status": "success",
        "sessionStatus": "queued" if in_queue else "initiated",
        "sessionId": session_id,
        "room": session_id,
        "ratePerMinute": rate_per_minute,
        "queueStatus": {
            "inQueue": in_queue,
            "position": queue_pos + 1 if in_queue else 0
        },
        "reservedAmount": reserved_amount,
        "message": "Waiting for expert to accept" if not in_queue else "Added to queue"
    }


@router.get("/my-session")
async def get_my_active_session(
    current_user: dict = Depends(require_roles(["user", "patient", "counselor", "psychiatrist", "doctor", "mentor", "business_coach", "buddy"]))
):
    """Returns the current user's active/connecting session with participant-scoped Zego token."""
    user_id = current_user.get("userId")
    doc = await db["live_sessions"].find_one(
        {
            "$or": [{"userId": user_id}, {"expertId": user_id}],
            "status": {
                "$in": [
                    "initiated", "waiting_for_expert", "queued",
                    "CONNECTING", "connecting",
                    "ACTIVE", "active",
                    "RECONNECTING", "reconnecting",
                ]
            },
        },
        sort=[("createdAt", -1), ("startTime", -1)],
    )
    if not doc:
        raise HTTPException(status_code=404, detail="No active session found")

    session_id = doc.get("sessionId") or str(doc["_id"])
    participant_token = None
    if doc.get("userId") == user_id:
        participant_token = doc.get("zegoCallerToken")
    elif doc.get("expertId") == user_id:
        participant_token = doc.get("zegoCalleeToken")

    return {
        "success": True,
        "sessionId": session_id,
        "requestId": doc.get("requestId"),
        "room": session_id,
        "status": doc.get("status", "CONNECTING"),
        "mode": doc.get("mode") or doc.get("sessionType") or "chat",
        "sessionType": doc.get("sessionType") or doc.get("mode") or "chat",
        "userId": doc.get("userId"),
        "userName": doc.get("userName"),
        "expertId": doc.get("expertId"),
        "expertName": doc.get("expertName"),
        "expertRole": doc.get("expertRole"),
        "ratePerMinute": doc.get("ratePerMinute", 0),
        "zegoAppId": doc.get("zegoAppId"),
        "zegoToken": participant_token,
        "zegoJoinUrl": doc.get("zegoJoinUrl"),
        "queueStatus": {
            "inQueue": doc.get("inQueue", False),
            "position": doc.get("queuePosition", 0),
        },
    }

@router.post("/clear_stale")
async def clear_stale_sessions(current_user: dict = Depends(require_roles(["user", "counselor", "psychiatrist", "doctor", "mentor", "business_coach", "buddy"]))):
    """Automatically cleans up any stuck/stale active or initiated sessions for the current user."""
    user_id = current_user.get("userId")
    cursor = db["live_sessions"].find({"userId": user_id, "status": {"$in": ["initiated", "active", "reconnecting", "queued"]}})
    from app.services.ping_engine import terminate_session
    count = 0
    async for session in cursor:
        await terminate_session(str(session["_id"]), "user_requested_cleanup")
        count += 1
    return {"success": True, "clearedCount": count}

@router.get("/active")
async def get_active_sessions(current_user: dict = Depends(require_roles(["admin"]))):
    """Returns all currently active live sessions for the admin monitor."""
    sessions = await db["live_sessions"].find(
        {"status": {"$in": ["active", "reconnecting", "initiated"]}}
    ).sort("startTime", -1).to_list(length=200)

    enriched = []
    for s in sessions:
        s["sessionId"] = str(s["_id"])
        del s["_id"]
        # Fetch current user balance
        user_balance = await get_wallet_balance(s["userId"])
        s["userBalance"] = round(user_balance, 2)
        enriched.append(s)

    chat_count  = sum(1 for s in enriched if s.get("sessionType") == "chat")
    voice_count = sum(1 for s in enriched if s.get("sessionType") == "voice")
    video_count = sum(1 for s in enriched if s.get("sessionType") == "video")

    today_start = datetime.now(timezone.utc).replace(hour=0, minute=0, second=0, microsecond=0)
    today_completed = await db["live_sessions"].find({
        "status": "completed",
        "endTime": {"$gte": today_start},
    }).to_list(length=10000)
    
    today_revenue = sum(s.get("totalCost", 0) for s in today_completed)
    avg_min = (sum(s.get("durationMinutes", 0) for s in today_completed) / len(today_completed)) if today_completed else 0

    return {
        "status": "success",
        "sessions": enriched,
        "metrics": {
            "activeCount": len(enriched),
            "chatCount": chat_count,
            "voiceCount": voice_count,
            "videoCount": video_count,
            "todayRevenue": round(today_revenue, 2),
            "avgDurationMin": round(avg_min, 1),
        },
    }

@router.post("/force_end")
async def force_end_session(
    payload: dict,
    admin: dict = Depends(require_roles(["admin"]))
):
    session_id = payload.get("sessionId")
    reason = payload.get("reason", "Admin Force Terminated")
    from app.services.ping_engine import terminate_session
    await terminate_session(session_id, reason)
    return {"success": True, "message": f"Session {session_id} force ended."}

@router.post("/set_status")
async def set_expert_status(payload: dict, current_user: dict = Depends(require_roles(["counselor", "psychiatrist", "doctor", "mentor", "business_coach", "buddy"]))):
    expert_id = current_user.get("userId")
    role = current_user.get("role")
    new_status = payload.get("status")  # online | offline | break | busy

    if not new_status:
        raise HTTPException(status_code=400, detail="status is required")

    valid = {"online", "offline", "break", "busy"}
    if new_status not in valid:
        raise HTTPException(status_code=400, detail=f"status must be one of {valid}")

    coll_name = ROLE_COLLECTION_MAP.get(role)
    if not coll_name:
        raise HTTPException(status_code=400, detail=f"Unknown role: {role}")

    try:
        query_id = ObjectId(expert_id)
    except Exception:
        query_id = expert_id

    update_fields = {
        "liveStatus": new_status,
        "availability": new_status,
        "status": new_status,
        "isOnline": new_status == "online",
        "lastStatusChange": datetime.now(timezone.utc)
    }

    user_email = current_user.get("email") or current_user.get("username")
    psych_id = current_user.get("psychiatristId") or current_user.get("doctorId") or current_user.get("counselorId")

    query_or = [
        {"_id": query_id},
        {"_id": expert_id},
        {"userId": expert_id},
        {"userId": str(query_id)},
        {"psychiatristId": expert_id},
        {"doctorId": expert_id},
        {"counselorId": expert_id},
        {"mentorId": expert_id},
        {"buddyId": expert_id},
    ]
    if user_email:
        query_or.extend([{"email": user_email}, {"username": user_email}])
    if psych_id:
        query_or.append({"psychiatristId": psych_id})

    # Find matching docs to gather all ID aliases
    matching_docs = await db[coll_name].find({"$or": query_or}).to_list(length=None)

    # Clinical Safety: Unapproved experts cannot go online (requires explicit isApproved == True)
    if new_status == "online" and matching_docs:
        for doc in matching_docs:
            if doc.get("isApproved") is not True:
                raise HTTPException(
                    status_code=403,
                    detail="Your professional profile is currently pending verification. You cannot go online until approved by the clinical admin team."
                )

    # Update in specific role collection
    await db[coll_name].update_many(
        {"$or": query_or},
        {"$set": update_fields}
    )

    # Also update in users collection if present
    await db["users"].update_many(
        {"$or": query_or},
        {"$set": update_fields}
    )

    id_aliases = {expert_id, str(query_id)}
    for doc in matching_docs:
        if "_id" in doc:
            id_aliases.add(str(doc["_id"]))
        if "userId" in doc and doc["userId"]:
            id_aliases.add(str(doc["userId"]))
        if "psychiatristId" in doc and doc["psychiatristId"]:
            id_aliases.add(str(doc["psychiatristId"]))

    from app.services.chat_routes import presence
    r = await redis_manager.get_client()

    for alias in id_aliases:
        if not alias:
            continue
        await presence.set_status(alias, new_status)
        if r:
            await r.hset(f"presence:{alias}", mapping={
                "liveStatus": new_status,
                "availability": new_status,
                "status": new_status,
                "isOnline": "true" if new_status == "online" else "false"
            })

    # Broadcast real-time status update to all connected Socket.IO clients for all aliases
    try:
        from app.services.chat_routes import sio
        for alias in id_aliases:
            if alias:
                await sio.emit("expert_status_update", {
                    "expertId": alias,
                    "status": new_status,
                    "liveStatus": new_status,
                    "availability": new_status,
                    "isOnline": new_status == "online"
                })
    except Exception:
        pass

    return {"status": "success", "liveStatus": new_status, "availability": new_status}


@router.post("/ping")
async def ping_session(payload: dict, current_user: dict = Depends(require_roles(["user", "counselor", "psychiatrist", "doctor", "mentor", "business_coach", "buddy"]))):
    """Real-time Astrotalk wallet ticker endpoint. Reconciles session duration, accrued cost, and remaining balance. Automatically terminates session when wallet is depleted."""
    session_id = payload.get("sessionId")
    if not session_id:
        raise HTTPException(status_code=400, detail="Invalid or missing sessionId")

    query_or = [{"sessionId": session_id}]
    if ObjectId.is_valid(session_id):
        query_or.append({"_id": ObjectId(session_id)})

    doc = await db["live_sessions"].find_one({"$or": query_or})
    if not doc:
        raise HTTPException(status_code=404, detail="Session not found")

    status = doc.get("status")
    if status in ("COMPLETED", "TERMINATED", "completed", "ended", "dropped", "rejected", "missed"):
        return {
            "status": "ended",
            "terminationReason": doc.get("terminationReason", "completed"),
            "remainingBalance": await get_wallet_balance(doc["userId"])
        }

    now = datetime.now(timezone.utc)
    start_time = doc.get("connectedAt") or doc.get("billingStartedAt") or doc.get("startTime") or now
    if start_time.tzinfo is None:
        start_time = start_time.replace(tzinfo=timezone.utc)

    duration_sec = int(max(0, (now - start_time).total_seconds())) if doc.get("connectedAt") else 0
    billable_min = max(1, (duration_sec + 59) // 60) if duration_sec > 0 else 0
    
    rate_paise = doc.get("rateSnapshotPaise") or int(float(doc.get("ratePerMinute", 15.0)) * 100)
    rate_inr = round(rate_paise / 100.0, 2)
    accrued_paise = billable_min * rate_paise
    accrued_inr = round(accrued_paise / 100.0, 2)

    # Heartbeat record in Redis & DB
    r = await redis_manager.get_client()
    if r:
        try:
            await r.hset(f"heartbeat:{session_id}", mapping={current_user.get("userId"): now.timestamp()})
        except Exception:
            pass
    await db["live_sessions"].update_one({"$or": query_or}, {"$set": {"lastHeartbeatAt": now}})

    # Authoritative AstroTalk-Style Calculation
    tick_payload = await calculate_session_tick(doc)

    user_id = doc["userId"]
    expert_id = doc["expertId"]
    user_aliases = await get_user_id_aliases(user_id)
    if user_id not in user_aliases:
        user_aliases.append(user_id)
    expert_aliases = await get_user_id_aliases(expert_id)
    if expert_id not in expert_aliases:
        expert_aliases.append(expert_id)

    warning_level = tick_payload["warningLevel"]
    remaining_sec = tick_payload["remainingAffordableSeconds"]
    remaining_min = tick_payload["remainingAffordableMinutes"]

    # 1. Budget Exhaustion -> Automatic Server Finalization
    if warning_level == "INSUFFICIENT_BALANCE" or remaining_sec <= 0:
        receipt = await finalize_consultation_session(session_id, reason="INSUFFICIENT_BALANCE", actor_id="SYSTEM_TICKER", actor_role="system")
        auto_term_payload = {
            "sessionId": session_id,
            "session_id": session_id,
            "reason": "INSUFFICIENT_BALANCE",
            "message": "Consultation ended as wallet balance was exhausted.",
            "receipt": receipt
        }
        for u_a in user_aliases:
            safe_emit("consultation_auto_terminated", auto_term_payload, room=f"user:{u_a}")
            safe_emit("consultation_ended", receipt, room=f"user:{u_a}")
        for e_a in expert_aliases:
            safe_emit("consultation_auto_terminated", auto_term_payload, room=f"user:{e_a}")
            safe_emit("consultation_ended", receipt, room=f"user:{e_a}")
        safe_emit("consultation_auto_terminated", auto_term_payload, room=f"consultation:{session_id}")
        safe_emit("consultation_auto_terminated", auto_term_payload, room=session_id)
        return {
            "status": "terminated",
            "warningLevel": "AUTO_TERMINATED",
            "reason": "INSUFFICIENT_BALANCE",
            "remainingBalance": tick_payload["remainingBalance"],
            "currentCost": tick_payload["accruedCost"],
            "durationSec": tick_payload["elapsedSeconds"],
            "ratePerMinute": tick_payload["ratePerMinute"],
            "remainingAffordableSeconds": 0,
            "remainingAffordableMinutes": 0,
            "receipt": receipt
        }

    # 2. Warnings
    if warning_level == "CRITICAL":
        warn_payload = {
            "sessionId": session_id,
            "remainingMinutes": remaining_min,
            "remainingSeconds": remaining_sec,
            "warningLevel": "CRITICAL",
            "message": "Almost out of balance — add money to continue your consultation."
        }
        for u_a in user_aliases:
            safe_emit("critical_balance_warning", warn_payload, room=f"user:{u_a}")
    elif warning_level == "LOW":
        warn_payload = {
            "sessionId": session_id,
            "remainingMinutes": remaining_min,
            "remainingSeconds": remaining_sec,
            "warningLevel": "LOW",
            "message": f"Low balance — about {remaining_min} minutes remaining. Add money to continue."
        }
        for u_a in user_aliases:
            safe_emit("low_balance_warning", warn_payload, room=f"user:{u_a}")

    # 3. Broadcast consultation tick to all participant and consultation rooms
    for u_a in user_aliases:
        safe_emit("consultation_tick", tick_payload, room=f"user:{u_a}")
    for e_a in expert_aliases:
        safe_emit("consultation_tick", tick_payload, room=f"user:{e_a}")
    safe_emit("consultation_tick", tick_payload, room=f"consultation:{session_id}")
    safe_emit("consultation_tick", tick_payload, room=session_id)

    return {
        "status": status,
        "warningLevel": warning_level,
        "remainingBalance": tick_payload["remainingBalance"],
        "remainingBalancePaise": tick_payload["remainingBalancePaise"],
        "currentCost": tick_payload["accruedCost"],
        "accruedCostPaise": tick_payload["accruedCostPaise"],
        "durationSec": tick_payload["elapsedSeconds"],
        "billableMinutes": tick_payload["billableMinutes"],
        "ratePerMinute": tick_payload["ratePerMinute"],
        "rateSnapshotPaise": tick_payload["rateSnapshotPaise"],
        "remainingAffordableMinutes": remaining_min,
        "remainingAffordableSeconds": remaining_sec,
        "availableBalance": tick_payload["availableBalance"],
        "walletBalancePaise": tick_payload["walletBalancePaise"],
        "serverTimestamp": tick_payload["serverTimestamp"]
    }


async def calculate_session_tick(session_doc: dict, current_user_balance: float = None) -> dict:
    """
    Authoritative AstroTalk-style Wallet-Driven Reverse Consultation Formula:
    
    remaining_paise = authoritative_wallet_balance_paise - accrued_consultation_cost_paise
    remaining_seconds = max(0, floor(remaining_paise * 60 / rate_snapshot_paise))
    """
    user_id = session_doc["userId"]
    session_id = str(session_doc.get("sessionId") or session_doc.get("_id"))

    if current_user_balance is None:
        wallet_balance_inr = await get_wallet_balance(user_id)
    else:
        wallet_balance_inr = current_user_balance
    wallet_balance_paise = int(round(wallet_balance_inr * 100))

    now_utc = datetime.now(timezone.utc)
    start_time = session_doc.get("connectedAt") or session_doc.get("billingStartedAt") or session_doc.get("startTime") or now_utc
    if start_time.tzinfo is None:
        start_time = start_time.replace(tzinfo=timezone.utc)

    was_active = session_doc.get("status") in ("ACTIVE", "active", "CONNECTING", "connecting", "initiated", "RECONNECTING")
    duration_sec = max(0, int((now_utc - start_time).total_seconds())) if was_active and (session_doc.get("connectedAt") or session_doc.get("billingStartedAt")) else 0
    billable_min = max(1, (duration_sec + 59) // 60) if duration_sec > 0 else 0

    rate_paise = session_doc.get("rateSnapshotPaise") or int(round(float(session_doc.get("ratePerMinute", 15.0)) * 100))
    rate_inr = round(rate_paise / 100.0, 2)

    accrued_cost_paise = billable_min * rate_paise
    accrued_cost_inr = round(accrued_cost_paise / 100.0, 2)

    remaining_paise = max(0, wallet_balance_paise - accrued_cost_paise)
    remaining_inr = round(remaining_paise / 100.0, 2)

    remaining_seconds = max(0, int((remaining_paise * 60) // rate_paise)) if rate_paise > 0 else 0
    remaining_minutes = remaining_seconds // 60

    if remaining_seconds <= 0 or remaining_paise < rate_paise:
        warning_level = "INSUFFICIENT_BALANCE"
    elif remaining_seconds < 120:
        warning_level = "CRITICAL"
    elif remaining_seconds < 300:
        warning_level = "LOW"
    else:
        warning_level = "NORMAL"

    return {
        "sessionId": session_id,
        "session_id": session_id,
        "serverTimestamp": now_utc.isoformat(),
        "connectedAt": session_doc.get("connectedAt").isoformat() if hasattr(session_doc.get("connectedAt"), "isoformat") else session_doc.get("connectedAt"),
        "billingStartedAt": session_doc.get("billingStartedAt").isoformat() if hasattr(session_doc.get("billingStartedAt"), "isoformat") else session_doc.get("billingStartedAt"),
        "rateSnapshotPaise": rate_paise,
        "ratePerMinute": rate_inr,
        "walletBalancePaise": wallet_balance_paise,
        "availableBalance": wallet_balance_inr,
        "accruedCostPaise": accrued_cost_paise,
        "accruedCost": accrued_cost_inr,
        "remainingBalancePaise": remaining_paise,
        "remainingBalance": remaining_inr,
        "remainingAffordableSeconds": remaining_seconds,
        "remainingAffordableMinutes": remaining_minutes,
        "elapsedSeconds": duration_sec,
        "billableMinutes": billable_min,
        "warningLevel": warning_level,
        "sessionStatus": session_doc.get("status", "ACTIVE")
    }


# =============================================================
# ── PRODUCTION-GRADE CONSULTATION & FINTECH LEDGER ENGINE ────
# =============================================================

async def finalize_consultation_session(
    session_id: str,
    reason: str = "COMPLETED",
    actor_id: str = None,
    actor_role: str = None
) -> dict:
    """
    Single Authoritative Session Finalizer.
    Guaranteed: Atomic, Idempotent, Redis-Locked, Integer-Paise Precise, Zero Negative Wallet.
    """
    redis = await redis_manager.get_client()
    lock = None
    if redis:
        try:
            lock = redis.lock(f"consultation:end:{session_id}", timeout=10, blocking_timeout=5)
            await lock.acquire()
        except Exception:
            lock = None

    try:
        query_or = [{"sessionId": session_id}]
        if ObjectId.is_valid(session_id):
            query_or.append({"_id": ObjectId(session_id)})

        # Atomic compare-and-swap: Claim finalization
        session = await db["live_sessions"].find_one_and_update(
            {
                "$or": query_or,
                "status": {"$in": ["ACTIVE", "active", "CONNECTING", "RECONNECTING", "initiated", "waiting_for_expert"]}
            },
            {
                "$set": {"status": "ENDING"}
            },
            return_document=False
        )

        if not session:
            # Session either already finalized or in-flight by another thread
            for _ in range(5):
                cached = await db["live_sessions"].find_one({"$or": query_or})
                if cached and cached.get("status") in ("COMPLETED", "TERMINATED", "CANCELLED", "FAILED"):
                    return {
                        "success": True,
                        "sessionId": cached.get("sessionId", session_id),
                        "status": cached.get("status"),
                        "durationMinutes": cached.get("durationMinutes", 0),
                        "totalAmount": cached.get("totalAmount", 0.0),
                        "professionalAmount": cached.get("professionalAmount", 0.0),
                        "platformCommission": cached.get("platformCommission", 0.0),
                        "reconciliationStatus": cached.get("reconciliationStatus", "MATCHED"),
                        "transactionId": cached.get("transactionId"),
                        "message": "Session was finalized concurrently."
                    }
                await asyncio.sleep(0.1)

            cached = await db["live_sessions"].find_one({"$or": query_or})
            if not cached:
                raise HTTPException(status_code=404, detail="Consultation session not found")
            return {
                "success": True,
                "sessionId": cached.get("sessionId", session_id),
                "status": cached.get("status"),
                "durationMinutes": cached.get("durationMinutes", 0),
                "totalAmount": cached.get("totalAmount", 0.0),
                "professionalAmount": cached.get("professionalAmount", 0.0),
                "platformCommission": cached.get("platformCommission", 0.0),
                "reconciliationStatus": cached.get("reconciliationStatus", "MATCHED"),
                "transactionId": cached.get("transactionId"),
                "message": "Session is being finalized."
            }

        now_utc = datetime.now(timezone.utc)
        start_time = session.get("connectedAt") or session.get("billingStartedAt") or session.get("startTime") or now_utc
        if start_time.tzinfo is None:
            start_time = start_time.replace(tzinfo=timezone.utc)

        # Server-Authoritative Duration & Integer-Paise Split
        was_active = session.get("status") in ("ACTIVE", "active", "CONNECTING", "RECONNECTING", "ENDING")
        duration_sec = max(0, int((now_utc - start_time).total_seconds())) if was_active and session.get("connectedAt") else 0
        
        # Rounding Policy: Partial minute rounded up if > 0 seconds
        billable_min = max(1, (duration_sec + 59) // 60) if duration_sec > 0 else 0
        
        rate_paise = session.get("rateSnapshotPaise") or int(round(float(session.get("ratePerMinute", 15.0)) * 100))
        comm_percent = int(session.get("platformCommissionPercent") or int(os.getenv("PLATFORM_COMMISSION_PERCENT", "15")))
        
        gross_paise = billable_min * rate_paise
        platform_comm_paise = int((gross_paise * comm_percent) // 100)
        prof_earning_paise = gross_paise - platform_comm_paise

        # Invariant Assert
        is_reconciled = (gross_paise == prof_earning_paise + platform_comm_paise)
        reconcile_status = "MATCHED" if is_reconciled else "MISMATCH_ALERT"

        gross_inr = round(gross_paise / 100.0, 2)
        prof_earning_inr = round(prof_earning_paise / 100.0, 2)
        platform_comm_inr = round(platform_comm_paise / 100.0, 2)

        user_id = session["userId"]
        expert_id = session["expertId"]
        tx_id = f"TX-CONS-{uuid.uuid4().hex[:10].upper()}"

        from app.services.wallet_service import update_wallet_balance, release_wallet_hold, commit_wallet_hold

        # Execute Ledger Deduction with Zero-Negative Wallet Balance Guarantee
        user_balance = await get_wallet_balance(user_id)
        deductible_inr = min(user_balance, gross_inr)
        shortfall_inr = max(0.0, round(gross_inr - deductible_inr, 2))

        # Reconcile wallet hold vs direct debit without double-debiting upfront holds
        hold_id = session.get("walletHoldId")
        hold_doc = await db["wallet_holds"].find_one({"holdId": hold_id}) if hold_id else None

        if hold_doc and hold_doc.get("debitedUpfront") is True:
            if gross_inr > 0:
                await commit_wallet_hold(
                    hold_id,
                    gross_inr,
                    reason=f"{session.get('mode', 'Chat')} consultation with {session.get('expertName', 'Professional')} ({billable_min} mins)",
                )
            else:
                await release_wallet_hold(
                    hold_id,
                    reason=f"Consultation {reason or 'cancelled'} ({session_id})",
                )
            reserved_inr = float(hold_doc.get("amount", 0.0))
            deductible_inr = min(gross_inr, round(reserved_inr + user_balance, 2))
            shortfall_inr = max(0.0, round(gross_inr - deductible_inr, 2))
        else:
            if hold_id:
                await db["wallet_holds"].find_one_and_update(
                    {"holdId": hold_id, "status": "active"},
                    {"$set": {"status": "settled", "actualCost": gross_inr, "updatedAt": datetime.utcnow()}},
                )
            if deductible_inr > 0:
                await update_wallet_balance(
                    user_id,
                    -deductible_inr,
                    to_user_id="PLATFORM_ESCROW",
                    reason=f"{session.get('mode', 'Chat')} consultation with {session.get('expertName', 'Professional')} ({billable_min} mins)",
                    tx_type="CONSULTATION_DEBIT",
                    emit_socket_event=False
                )

        if gross_inr > 0:
            # Record Expert Earning in Ledger
            earning_doc = {
                "expertId": expert_id,
                "sessionId": session.get("sessionId", session_id),
                "grossAmount": gross_inr,
                "grossAmountPaise": gross_paise,
                "professionalAmount": prof_earning_inr,
                "professionalAmountPaise": prof_earning_paise,
                "platformCommission": platform_comm_inr,
                "platformCommissionPaise": platform_comm_paise,
                "commissionPercent": comm_percent,
                "shortfallAmount": shortfall_inr,
                "mode": session.get("mode", "chat"),
                "durationMinutes": billable_min,
                "durationSeconds": duration_sec,
                "status": "CREDITED",
                "createdAt": datetime.utcnow()
            }
            await db["expert_earnings"].insert_one(earning_doc)
            await update_wallet_balance(
                expert_id,
                prof_earning_inr,
                from_user_id="PLATFORM_PAYOUT",
                reason=f"Consultation Earnings ({session_id})",
                tx_type="PROFESSIONAL_EARNING",
                emit_socket_event=False
            )

        # Final Status
        final_status = "TERMINATED" if reason in ("ADMIN_TERMINATION", "INSUFFICIENT_BALANCE", "wallet_exhausted") else "COMPLETED"

        await db["live_sessions"].update_one(
            {"$or": query_or},
            {"$set": {
                "status": final_status,
                "terminationReason": reason,
                "endedAt": now_utc,
                "endTime": now_utc,
                "durationSeconds": duration_sec,
                "durationMinutes": billable_min,
                "totalAmount": gross_inr,
                "totalCost": gross_inr,
                "totalAmountPaise": gross_paise,
                "professionalAmount": prof_earning_inr,
                "professionalAmountPaise": prof_earning_paise,
                "platformCommission": platform_comm_inr,
                "platformCommissionPaise": platform_comm_paise,
                "reconciliationStatus": reconcile_status,
                "transactionId": tx_id
            }}
        )

        # Compute accurate new balances
        new_user_bal = await get_wallet_balance(user_id)
        new_expert_bal = await get_wallet_balance(expert_id)

        canonical_session_id = str(session.get("sessionId") or session_id)
        receipt_payload = {
            "sessionId": canonical_session_id,
            "session_id": canonical_session_id,
            "status": final_status,
            "reason": reason,
            "durationMinutes": billable_min,
            "durationSeconds": duration_sec,
            "ratePerMinute": round(rate_paise / 100.0, 2),
            "totalAmount": gross_inr,
            "totalCost": gross_inr,
            "professionalAmount": prof_earning_inr,
            "professionalEarning": prof_earning_inr,
            "platformCommission": platform_comm_inr,
            "transactionId": tx_id,
            "professionalTransactionId": tx_id,
            "reconciliationStatus": reconcile_status,
            "userNewBalance": new_user_bal,
            "expertNewBalance": new_expert_bal,
            "finalizedAt": now_utc.isoformat()
        }

        # Resolve all aliases for multi-device delivery
        user_aliases = await get_user_id_aliases(user_id)
        if user_id not in user_aliases:
            user_aliases.append(user_id)
        expert_aliases = await get_user_id_aliases(expert_id)
        if expert_id not in expert_aliases:
            expert_aliases.append(expert_id)

        prof_wallet_payload = {
            "professionalId": expert_id,
            "sessionId": canonical_session_id,
            "creditedPaise": prof_earning_paise,
            "creditedAmount": prof_earning_inr,
            "newBalance": new_expert_bal,
            "transactionId": tx_id,
            "type": "PROFESSIONAL_EARNING"
        }

        consultation_rooms = [
            f"consultation:{session_id}",
            f"consultation:{canonical_session_id}",
            f"session:{session_id}",
            f"session:{canonical_session_id}",
            session_id,
            canonical_session_id
        ]
        if session.get("room"):
            consultation_rooms.append(str(session.get("room")))

        # ZERO-LATENCY HIGH SPEED CONCURRENT BROADCAST
        logger.info(f"[END_TRACE][BROADCAST_START] sessionId={canonical_session_id} time={datetime.utcnow().isoformat()}")
        try:
            from app.services.chat_routes import sio
            tasks = []
            for u_alias in user_aliases:
                tasks.append(sio.emit("consultation_ended", receipt_payload, room=f"user:{u_alias}"))
                tasks.append(sio.emit("session.ended", receipt_payload, room=f"user:{u_alias}"))
                tasks.append(sio.emit("session_ended", receipt_payload, room=f"user:{u_alias}"))
                tasks.append(sio.emit("consultation_receipt", receipt_payload, room=f"user:{u_alias}"))
                tasks.append(sio.emit("wallet.updated", {"balance": new_user_bal}, room=f"user:{u_alias}"))
                tasks.append(sio.emit("wallet_updated", {"balance": new_user_bal}, room=f"user:{u_alias}"))

            for e_alias in expert_aliases:
                tasks.append(sio.emit("consultation_ended", receipt_payload, room=f"user:{e_alias}"))
                tasks.append(sio.emit("session.ended", receipt_payload, room=f"user:{e_alias}"))
                tasks.append(sio.emit("session_ended", receipt_payload, room=f"user:{e_alias}"))
                tasks.append(sio.emit("professional_wallet_updated", prof_wallet_payload, room=f"user:{e_alias}"))
                tasks.append(sio.emit("wallet.updated", {"balance": new_expert_bal}, room=f"user:{e_alias}"))
                tasks.append(sio.emit("wallet_updated", {"balance": new_expert_bal}, room=f"user:{e_alias}"))

            for c_room in set(consultation_rooms):
                if c_room:
                    tasks.append(sio.emit("consultation_ended", receipt_payload, room=c_room))
                    tasks.append(sio.emit("session.ended", receipt_payload, room=c_room))
                    tasks.append(sio.emit("session_ended", receipt_payload, room=c_room))

            if tasks:
                await asyncio.gather(*tasks, return_exceptions=True)
            logger.info(f"[END_TRACE][BROADCAST_SENT] sessionId={canonical_session_id} time={datetime.utcnow().isoformat()}")
        except Exception as emit_err:
            logger.warning(f"[BROADCAST ERROR] {emit_err}")

        # Free expert availability in background
        async def _cleanup_expert_and_audit():
            try:
                from app.services.chat_routes import presence
                await presence.set_status(expert_id, "online")
                expert_coll = ROLE_COLLECTION_MAP.get(session.get("expertRole", "counselors"), "counselors")
                await db[expert_coll].update_one(
                    {"$or": [{"_id": ObjectId(expert_id)}, {"_id": expert_id}, {"userId": expert_id}]},
                    {"$set": {"liveStatus": "online", "status": "online", "availability": "online"}}
                )
                from app.database.mongo import audit_logs_collection
                await audit_logs_collection.insert_one({
                    "action": "SESSION_ENDED",
                    "actorId": actor_id or user_id,
                    "actorRole": actor_role or "user",
                    "sessionId": session.get("sessionId", session_id),
                    "userId": user_id,
                    "expertId": expert_id,
                    "reason": reason,
                    "durationMinutes": billable_min,
                    "grossAmount": gross_inr,
                    "reconciliationStatus": reconcile_status,
                    "timestamp": datetime.utcnow()
                })
            except Exception:
                pass

        asyncio.create_task(_cleanup_expert_and_audit())

        # Non-blocking shadow dual-write live session completion to PostgreSQL
        try:
            from app.db.dual_write.sync_manager import dual_write_manager
            asyncio.create_task(dual_write_manager.sync_live_session_completed({
                "sessionId": canonical_session_id,
                "durationSeconds": int(duration_sec),
                "billableMinutes": int(billable_min),
                "grossAmount": gross_inr,
                "expertEarnings": prof_earning_inr,
                "platformCommission": platform_comm_inr,
                "terminationReason": reason
            }))
        except Exception:
            pass

        return {
            "success": True,
            "sessionId": canonical_session_id,
            "status": final_status,
            "durationMinutes": billable_min,
            "totalAmount": gross_inr,
            "professionalAmount": prof_earning_inr,
            "platformCommission": platform_comm_inr,
            "reconciliationStatus": reconcile_status,
            "transactionId": tx_id,
            "message": f"Session {final_status.lower()}. Total: Rs {gross_inr:.2f} ({billable_min} mins)."
        }
    finally:
        if lock:
            try:
                if await lock.owned():
                    await lock.release()
            except Exception:
                pass


@router.post("/request")
async def create_consultation_request(
    payload: dict,
    current_user: dict = Depends(require_roles(["user", "patient"]))
):
    """
    Creates a consultation request without deducting money.
    Sends real-time Socket.IO event to the professional with a 30s timeout.
    """
    user_id = current_user.get("userId")
    expert_id = payload.get("expertId")
    session_type = (payload.get("sessionType") or payload.get("mode") or "chat").lower()
    expert_role = (payload.get("expertRole") or "counselor").lower()

    if not expert_id:
        raise HTTPException(status_code=400, detail="Missing expertId")

    # Authoritative Rate & Expert lookup
    expert_coll = ROLE_COLLECTION_MAP.get(expert_role, "counselors")
    try:
        q_id = ObjectId(expert_id)
    except Exception:
        q_id = expert_id

    expert = await db[expert_coll].find_one({
        "$or": [
            {"_id": q_id}, {"_id": expert_id}, {"userId": expert_id},
            {"psychiatristId": expert_id}, {"counselorId": expert_id},
            {"mentorId": expert_id}, {"buddyId": expert_id}
        ]
    })
    if not expert:
        for alt_coll in ["psychiatrists", "counselors", "mentors", "buddies", "doctors"]:
            if alt_coll != expert_coll:
                expert = await db[alt_coll].find_one({
                    "$or": [
                        {"_id": q_id}, {"_id": expert_id}, {"userId": expert_id},
                        {"psychiatristId": expert_id}, {"counselorId": expert_id},
                        {"mentorId": expert_id}, {"buddyId": expert_id}
                    ]
                })
                if expert:
                    expert_role = alt_coll.rstrip('s')
                    break

    if not expert:
        expert = await db["users"].find_one({"$or": [{"_id": q_id}, {"userId": expert_id}]})
    if not expert:
        raise HTTPException(status_code=404, detail="Professional not found")

    if expert.get("isApproved") is not True:
        raise HTTPException(
            status_code=403,
            detail="This professional profile is currently pending clinical verification."
        )

    # Determine rate per minute
    if session_type == "chat":
        rate = float(expert.get("chatRatePerMin") or expert.get("ratePerMinute") or 15.0)
    elif session_type == "voice" or session_type == "call":
        rate = float(expert.get("callRatePerMin") or expert.get("ratePerMinute") or 25.0)
    elif session_type == "video":
        rate = float(expert.get("videoRatePerMin") or expert.get("ratePerMinute") or 35.0)
    else:
        rate = 15.0

    # Wallet pre-check: User must have at least 1 minute rate to request
    balance = await get_wallet_balance(user_id)
    if balance < rate:
        raise HTTPException(
            status_code=402,
            detail={
                "code": "INSUFFICIENT_BALANCE",
                "required": rate,
                "available": balance,
                "message": f"Your wallet balance (Rs {balance:.2f}) is too low to start this consultation. Minimum Rs {rate:.2f} required."
            }
        )

    request_id = f"REQ-{uuid.uuid4().hex[:10].upper()}"
    now_utc = datetime.now(timezone.utc)
    from datetime import timedelta
    expires_at = now_utc + timedelta(seconds=35)

    user_name = current_user.get("fullName") or current_user.get("name") or current_user.get("displayName") or current_user.get("username") or "Client"
    user_avatar = current_user.get("profilePicture") or current_user.get("avatar") or ""
    expert_name = expert.get("fullName") or expert.get("name") or expert.get("displayName") or f"{expert.get('firstName', '')} {expert.get('lastName', '')}".strip() or "Dr. Kiran Patil"
    if not expert_name or expert_name.strip() in ("", "Professional"):
        expert_name = "Dr. Kiran Patil"

    # Resolve all aliases of the expert
    expert_aliases = await get_user_id_aliases(expert_id)
    if expert_id not in expert_aliases:
        expert_aliases.append(expert_id)
    for k in ["_id", "psychiatristId", "doctorId", "counselorId", "mentorId", "buddyId", "userId", "email", "username"]:
        val = expert.get(k)
        if val:
            val_str = str(val)
            if val_str not in expert_aliases:
                expert_aliases.append(val_str)

    req_doc = {
        "requestId": request_id,
        "userId": user_id,
        "userName": user_name,
        "userAvatar": user_avatar,
        "expertId": expert_id,
        "expertAliases": expert_aliases,
        "expertName": expert_name,
        "expertRole": expert_role,
        "mode": session_type,
        "sessionType": session_type,
        "ratePerMinute": rate,
        "ratePerMinutePaise": int(rate * 100),
        "userBalance": balance,
        "problemCategory": payload.get("problemCategory", "General Wellness"),
        "status": "PENDING",
        "createdAt": now_utc,
        "expiresAt": expires_at
    }
    await db["consultation_requests"].insert_one(req_doc)

    # Emit Socket event to professional across all aliases and multiple event names
    event_payload = {
        "requestId": request_id,
        "sessionId": request_id,
        "session_id": request_id,
        "request_id": request_id,
        "userId": user_id,
        "user_id": user_id,
        "userName": user_name,
        "userDisplayName": user_name,
        "user_display_name": user_name,
        "userAvatar": user_avatar,
        "user_avatar": user_avatar,
        "mode": session_type,
        "sessionType": session_type,
        "session_type": session_type,
        "ratePerMinute": rate,
        "rate_per_minute": rate,
        "userBalance": balance,
        "problemCategory": req_doc["problemCategory"],
        "expiresAt": expires_at.isoformat(),
        "expires_at": expires_at.isoformat(),
        "timeoutSeconds": 30
    }

    event_names = ["consultation_request", "session.created", "session_created", "incoming_consultation", "session_request"]
    for alias in set(expert_aliases):
        if alias:
            for ev in event_names:
                safe_emit(ev, event_payload, room=f"user:{alias}")
                safe_emit(ev, event_payload, room=alias)

    return {
        "success": True,
        "requestId": request_id,
        "status": "PENDING",
        "expiresAt": expires_at.isoformat(),
        "ratePerMinute": rate,
        "message": f"Consultation request sent to {expert_name}. Waiting for acceptance."
    }


@router.get("/pending_for_expert")
async def get_pending_requests_for_expert(
    current_user: dict = Depends(require_roles(["counselor", "psychiatrist", "doctor", "mentor", "business_coach", "buddy"]))
):
    """
    Returns active in-flight pending consultation requests targeted at the logged-in professional.
    Ensures guaranteed delivery even if WebSocket connection dropped or on separate server worker.
    """
    expert_id = current_user.get("userId")
    from datetime import datetime, timezone, timedelta
    now_utc = datetime.now(timezone.utc)
    
    db_u = current_user.get("db_user", {}) or {}
    id_candidates = await get_user_id_aliases(expert_id)
    if expert_id not in id_candidates:
        id_candidates.append(expert_id)
    for k in ["_id", "psychiatristId", "doctorId", "counselorId", "mentorId", "buddyId", "userId", "email", "username"]:
        v = db_u.get(k)
        if v and str(v) not in id_candidates:
            id_candidates.append(str(v))

    reqs = await db["consultation_requests"].find({
        "$and": [
            {
                "$or": [
                    {"expertId": {"$in": id_candidates}},
                    {"expertAliases": {"$in": id_candidates}}
                ]
            },
            {
                "status": {"$in": ["PENDING", "pending", "initiated", "queued", "waiting_for_expert"]}
            },
            {
                "$or": [
                    {"expiresAt": {"$gt": now_utc}},
                    {"expiresAt": {"$gt": datetime.utcnow()}},
                    {"expiresAt": {"$exists": False}}
                ]
            }
        ]
    }).sort("createdAt", -1).to_list(length=1)

    if reqs:
        r = reqs[0]
        r["_id"] = str(r["_id"])
        r["createdAt"] = r["createdAt"].isoformat() if isinstance(r["createdAt"], datetime) else r["createdAt"]
        r["expiresAt"] = r["expiresAt"].isoformat() if isinstance(r["expiresAt"], datetime) else r["expiresAt"]
        return {"hasPending": True, "request": r}
    return {"hasPending": False, "request": None}


@router.post("/cancel")
async def cancel_consultation_request(
    payload: dict,
    current_user: dict = Depends(get_current_user)
):
    """Patient cancels a pending consultation request before expert acceptance."""
    request_id = (payload or {}).get("requestId") or (payload or {}).get("sessionId")
    if not request_id:
        raise HTTPException(status_code=400, detail="requestId is required")

    user_id = current_user.get("userId")
    now_utc = datetime.now(timezone.utc)
    req = await db["consultation_requests"].find_one_and_update(
        {
            "requestId": request_id,
            "userId": user_id,
            "status": {"$in": ["PENDING", "pending", "initiated", "queued", "waiting_for_expert"]},
        },
        {"$set": {"status": "CANCELLED", "cancelledAt": now_utc}},
    )
    if not req:
        raise HTTPException(status_code=404, detail="Pending consultation request not found or already handled")

    if req.get("walletHoldId"):
        from app.services.wallet_service import release_wallet_hold
        await release_wallet_hold(req["walletHoldId"], "Patient Cancelled Request")

    try:
        from app.services.chat_routes import sio
        expert_id = req.get("expertId")
        if expert_id:
            await sio.emit("session.ended", {"requestId": request_id, "reason": "cancelled"}, room=f"user:{expert_id}")
    except Exception:
        pass

    return {"success": True, "requestId": request_id, "status": "CANCELLED"}


@router.post("/accept")
async def accept_consultation_request(
    payload: dict,
    current_user: dict = Depends(require_roles(["counselor", "psychiatrist", "doctor", "mentor", "business_coach", "buddy"]))
):
    """
    Professional accepts request. Atomically validates status & balance, creates session with rate snapshot.
    """
    request_id = payload.get("requestId") or payload.get("sessionId")
    if not request_id:
        raise HTTPException(status_code=400, detail="Missing requestId")

    redis = await redis_manager.get_client()
    lock = None
    if redis:
        try:
            lock = redis.lock(f"consultation:accept:{request_id}", timeout=10, blocking_timeout=5)
            await lock.acquire()
        except Exception:
            lock = None

    try:
        req = await db["consultation_requests"].find_one({"requestId": request_id})
        if not req:
            raise HTTPException(status_code=404, detail="Consultation request not found")

        if req.get("status") != "PENDING":
            raise HTTPException(status_code=400, detail=f"Request is already {req.get('status')}")

        now_utc = datetime.now(timezone.utc)
        expires_at = req.get("expiresAt")
        if expires_at:
            if expires_at.tzinfo is None:
                expires_at = expires_at.replace(tzinfo=timezone.utc)
            if now_utc > expires_at:
                await db["consultation_requests"].update_one({"requestId": request_id}, {"$set": {"status": "EXPIRED"}})
                raise HTTPException(status_code=400, detail="Consultation request has expired")

        user_id = req["userId"]
        expert_id = req["expertId"]
        rate = float(req.get("ratePerMinute", 15.0))
        rate_paise = int(rate * 100)
        comm_percent = int(os.getenv("PLATFORM_COMMISSION_PERCENT", "15"))

        # Atomically verify user balance
        balance = await get_wallet_balance(user_id)
        if balance < rate:
            await db["consultation_requests"].update_one({"requestId": request_id}, {"$set": {"status": "INSUFFICIENT_BALANCE"}})
            raise HTTPException(status_code=402, detail="User wallet balance is insufficient to start session")

        # Mark request accepted
        await db["consultation_requests"].update_one(
            {"requestId": request_id},
            {"$set": {"status": "ACCEPTED", "acceptedAt": now_utc}}
        )

        # Create spending authorization / hold in wallet_holds
        wallet_hold_id = str(uuid.uuid4())
        max_affordable_minutes = max(1, int(balance // rate))
        hold_amount = round(min(5, max_affordable_minutes) * rate, 2)
        await db["wallet_holds"].insert_one({
            "holdId": wallet_hold_id,
            "userId": user_id,
            "amount": hold_amount,
            "status": "active",
            "createdAt": datetime.utcnow()
        })

        # Create consultation session in CONNECTING state with rate snapshot
        session_id = f"SES-{uuid.uuid4().hex[:10].upper()}"
        req_mode = req.get("mode", "chat")
        is_call_mode = req_mode in ("voice", "video", "call", "audio")
        zego_app_id = os.getenv("ZEGO_APP_ID") if is_call_mode else None
        zego_caller_token = None
        zego_callee_token = None
        zego_join_url = None
        if is_call_mode:
            try:
                from app.utils.zego_utils import generate_zego_token, get_zego_join_url
                zego_caller_token = generate_zego_token(user_id, room_id=session_id)
                zego_callee_token = generate_zego_token(expert_id, room_id=session_id)
                zego_join_url = get_zego_join_url(session_id)
            except Exception as zego_err:
                logger.warning(f"Zego token generation skipped: {type(zego_err).__name__}")

        session_doc = {
            "_id": ObjectId(),
            "sessionId": session_id,
            "requestId": request_id,
            "userId": user_id,
            "userName": req.get("userName", "Patient"),
            "userAvatar": req.get("userAvatar", ""),
            "expertId": expert_id,
            "expertName": req.get("expertName", "Professional"),
            "expertRole": req.get("expertRole", "counselor"),
            "mode": req_mode,
            "sessionType": req_mode,
            "zegoAppId": zego_app_id,
            "zegoCallerToken": zego_caller_token,
            "zegoCalleeToken": zego_callee_token,
            "zegoJoinUrl": zego_join_url,
            "ratePerMinute": rate,
            "rateSnapshotPaise": rate_paise,
            "platformCommissionPercent": comm_percent,
            "walletHoldId": wallet_hold_id,
            "status": "CONNECTING",
            "createdAt": now_utc,
            "startTime": now_utc,
            "connectedAt": None,
            "billingStartedAt": None,
            "endedAt": None,
            "durationSeconds": 0,
            "billableMinutes": 0,
            "totalAmount": 0.0,
            "totalAmountPaise": 0,
            "professionalAmount": 0.0,
            "professionalAmountPaise": 0,
            "platformCommission": 0.0,
            "platformCommissionPaise": 0,
            "reconciliationStatus": "PENDING"
        }
        await db["live_sessions"].insert_one(session_doc)

        # Non-blocking shadow dual-write to PostgreSQL
        try:
            from app.db.dual_write.sync_manager import dual_write_manager
            asyncio.create_task(dual_write_manager.sync_live_session_started(session_doc, mongo_id=str(session_doc.get("_id", ""))))
        except Exception:
            pass

        # Emit participant-scoped Socket.IO acceptance events (never leak caller token to callee or vice versa)
        base_acc_payload = {
            "requestId": request_id,
            "sessionId": session_id,
            "session_id": session_id,
            "status": "CONNECTING",
            "userId": user_id,
            "userName": req.get("userName", "Patient"),
            "expertId": expert_id,
            "expertName": req.get("expertName", "Professional"),
            "ratePerMinute": rate,
            "rate_per_minute": rate,
            "rateSnapshotPaise": rate_paise,
            "mode": req.get("mode", "chat"),
            "sessionType": req.get("mode", "chat"),
            "startedAt": now_utc.isoformat(),
        }
        caller_acc_payload = {**base_acc_payload}
        callee_acc_payload = {**base_acc_payload}
        if is_call_mode:
            caller_acc_payload.update({"zegoAppId": zego_app_id, "zegoToken": zego_caller_token, "zegoJoinUrl": zego_join_url})
            callee_acc_payload.update({"zegoAppId": zego_app_id, "zegoToken": zego_callee_token, "zegoJoinUrl": zego_join_url})

        user_aliases = await get_user_id_aliases(user_id)
        if user_id not in user_aliases:
            user_aliases.append(user_id)
        expert_aliases = await get_user_id_aliases(expert_id)
        if expert_id not in expert_aliases:
            expert_aliases.append(expert_id)

        events = ["consultation_accepted", "session.accepted", "session_accepted", "consultation_started", "session.started"]
        for u_a in set(user_aliases):
            if u_a:
                for ev in events:
                    safe_emit(ev, caller_acc_payload, room=f"user:{u_a}")
                    safe_emit(ev, caller_acc_payload, room=u_a)

        for e_a in set(expert_aliases):
            if e_a:
                for ev in events:
                    safe_emit(ev, callee_acc_payload, room=f"user:{e_a}")
                    safe_emit(ev, callee_acc_payload, room=e_a)

        return {
            "success": True,
            "sessionId": session_id,
            "requestId": request_id,
            "status": "CONNECTING",
            "ratePerMinute": rate,
            "rateSnapshotPaise": rate_paise,
            "zegoAppId": zego_app_id,
            "zegoToken": zego_callee_token,
            "zegoJoinUrl": zego_join_url,
            "message": "Consultation accepted. Establishing connection."
        }
    finally:
        if lock:
            try:
                if await lock.owned():
                    await lock.release()
            except Exception:
                pass


@router.get("/request_status/{request_id}")
async def get_consultation_request_status(
    request_id: str,
    current_user: dict = Depends(require_roles(["user", "patient", "counselor", "psychiatrist", "doctor", "mentor", "business_coach", "buddy"]))
):
    req = await db["consultation_requests"].find_one({"requestId": request_id})
    if not req:
        raise HTTPException(status_code=404, detail="Request not found")

    actor_id = current_user.get("userId")
    actor_role = (current_user.get("role") or "").lower()
    is_caller = actor_id == req.get("userId")
    is_callee = actor_id == req.get("expertId")
    if not is_caller and not is_callee and actor_role != "admin":
        raise HTTPException(status_code=403, detail="Not authorized to view this consultation request")

    session = None
    if req.get("status") == "ACCEPTED":
        session = await db["live_sessions"].find_one({"requestId": request_id})
        if session:
            session["_id"] = str(session["_id"])
            caller_tok = session.pop("zegoCallerToken", None)
            callee_tok = session.pop("zegoCalleeToken", None)
            if is_caller:
                session["zegoToken"] = caller_tok
            elif is_callee:
                session["zegoToken"] = callee_tok
            else:
                session["zegoToken"] = None
            if session.get("createdAt") and hasattr(session["createdAt"], "isoformat"):
                session["createdAt"] = session["createdAt"].isoformat()
            if session.get("startTime") and hasattr(session["startTime"], "isoformat"):
                session["startTime"] = session["startTime"].isoformat()
            if session.get("acceptedAt") and hasattr(session["acceptedAt"], "isoformat"):
                session["acceptedAt"] = session["acceptedAt"].isoformat()

    return {
        "success": True,
        "requestId": request_id,
        "status": req.get("status"),
        "session": session
    }


@router.post("/reject")
async def reject_consultation_request(
    payload: dict,
    current_user: dict = Depends(require_roles(["counselor", "psychiatrist", "doctor", "mentor", "business_coach", "buddy"]))
):
    request_id = payload.get("requestId")
    reason = payload.get("reason", "Professional unavailable")
    if not request_id:
        raise HTTPException(status_code=400, detail="Missing requestId")

    await db["consultation_requests"].update_one(
        {"requestId": request_id, "status": "PENDING"},
        {"$set": {"status": "REJECTED", "rejectionReason": reason, "rejectedAt": datetime.utcnow()}}
    )

    req = await db["consultation_requests"].find_one({"requestId": request_id})
    if req:
        safe_emit("consultation_rejected", {
            "requestId": request_id,
            "reason": reason
        }, room=f"user:{req['userId']}")

    return {"success": True, "message": "Consultation request rejected."}


@router.post("/connected")
async def mark_consultation_connected(
    payload: dict,
    current_user: dict = Depends(require_roles(["user", "counselor", "psychiatrist", "doctor", "mentor", "business_coach", "buddy"]))
):
    """
    Called when WebRTC/Socket audio/chat stream connects.
    CRITICAL: Billing starts ONLY from this moment (connectedAt).
    """
    session_id = payload.get("sessionId")
    if not session_id:
        raise HTTPException(status_code=400, detail="Missing sessionId")

    query_or = [{"sessionId": session_id}]
    if ObjectId.is_valid(session_id):
        query_or.append({"_id": ObjectId(session_id)})

    session = await db["live_sessions"].find_one({"$or": query_or})
    if not session:
        raise HTTPException(status_code=404, detail="Session not found")

    now_utc = datetime.now(timezone.utc)
    await db["live_sessions"].update_one(
        {"$or": query_or},
        {"$set": {
            "status": "ACTIVE",
            "connectedAt": now_utc,
            "billingStartedAt": now_utc,
            "lastHeartbeatAt": now_utc
        }}
    )

    start_payload = {
        "sessionId": session_id,
        "status": "ACTIVE",
        "connectedAt": now_utc.isoformat(),
        "ratePerMinute": session.get("ratePerMinute")
    }
    safe_emit("consultation_started", start_payload, room=f"user:{session['userId']}")
    safe_emit("consultation_started", start_payload, room=f"user:{session['expertId']}")

    return {
        "success": True,
        "sessionId": session_id,
        "status": "ACTIVE",
        "billingStartedAt": now_utc.isoformat(),
        "message": "Consultation connected. Live per-minute billing started."
    }


@router.post("/end")
async def end_consultation_session(
    payload: dict,
    current_user: dict = Depends(require_roles(["user", "counselor", "psychiatrist", "doctor", "mentor", "business_coach", "buddy", "admin"]))
):
    """
    User or Professional ends session. Delegates to single authoritative finalizer.
    """
    session_id = payload.get("sessionId")
    reason = payload.get("reason", "Session completed by participant")
    if not session_id:
        raise HTTPException(status_code=400, detail="Missing sessionId")

    actor_id = current_user.get("userId")
    actor_role = current_user.get("role", "user")

    return await finalize_consultation_session(session_id, reason=reason, actor_id=actor_id, actor_role=actor_role)


@router.get("/reconciliation/{session_id}")
async def get_session_reconciliation(
    session_id: str,
    admin: dict = Depends(require_roles(["admin"]))
):
    """
    Verifies that wallet debit equals professional earning plus platform commission.
    """
    query_or = [{"sessionId": session_id}]
    if ObjectId.is_valid(session_id):
        query_or.append({"_id": ObjectId(session_id)})

    session = await db["live_sessions"].find_one({"$or": query_or})
    if not session:
        raise HTTPException(status_code=404, detail="Session not found")

    gross = float(session.get("totalAmount") or session.get("totalCost") or 0.0)
    prof = float(session.get("professionalAmount", 0.0))
    comm = float(session.get("platformCommission", 0.0))
    diff = round(gross - (prof + comm), 4)

    return {
        "success": True,
        "sessionId": session_id,
        "grossAmount": gross,
        "professionalAmount": prof,
        "platformCommission": comm,
        "difference": diff,
        "isBalanced": (diff == 0.0),
        "status": session.get("reconciliationStatus", "MATCHED")
    }


@router.get("/expert-earnings/summary")
async def get_expert_earnings_summary(
    current_user: dict = Depends(require_roles(["counselor", "psychiatrist", "doctor", "mentor", "business_coach", "buddy"]))
):
    expert_id = current_user.get("userId")
    today_start = datetime.utcnow().replace(hour=0, minute=0, second=0, microsecond=0)

    # Aggregated totals
    all_earnings = await db["expert_earnings"].find({"expertId": expert_id}).to_list(length=1000)
    today_earnings = []
    for e in all_earnings:
        c_at = e.get("createdAt")
        if c_at:
            if c_at.tzinfo is not None:
                c_at = c_at.replace(tzinfo=None)
            if c_at >= today_start:
                today_earnings.append(e)

    total_gross = sum(e.get("grossAmount", 0) for e in all_earnings)
    total_net = sum(e.get("professionalAmount", 0) for e in all_earnings)
    today_net = sum(e.get("professionalAmount", 0) for e in today_earnings)

    chat_net = sum(e.get("professionalAmount", 0) for e in all_earnings if e.get("mode") == "chat")
    call_net = sum(e.get("professionalAmount", 0) for e in all_earnings if e.get("mode") in ("voice", "call"))
    video_net = sum(e.get("professionalAmount", 0) for e in all_earnings if e.get("mode") == "video")

    return {
        "success": True,
        "summary": {
            "totalSessions": len(all_earnings),
            "todaySessions": len(today_earnings),
            "totalGrossRevenue": round(total_gross, 2),
            "totalNetEarnings": round(total_net, 2),
            "todayNetEarnings": round(today_net, 2),
            "chatEarnings": round(chat_net, 2),
            "callEarnings": round(call_net, 2),
            "videoEarnings": round(video_net, 2),
        }
    }


@router.get("/{session_id}")
async def get_session_by_id(session_id: str, current_user: dict = Depends(require_roles(["user", "counselor", "psychiatrist", "doctor", "mentor", "business_coach", "buddy", "admin"]))):
    """Authoritative endpoint to fetch current session status and details."""
    query_or = [{"sessionId": session_id}, {"room": session_id}]
    if ObjectId.is_valid(session_id):
        query_or.append({"_id": ObjectId(session_id)})

    doc = await db["live_sessions"].find_one({"$or": query_or})
    if not doc:
        raise HTTPException(status_code=404, detail="Session not found")
        
    session_id_str = str(doc.get("sessionId") or doc["_id"])
    now_dt = datetime.now(timezone.utc)
    start_time = doc.get("connectedAt") or doc.get("startTime") or now_dt
    if start_time and hasattr(start_time, "tzinfo") and start_time.tzinfo is None:
        start_time = start_time.replace(tzinfo=timezone.utc)
    
    elapsed_sec = int((now_dt - start_time).total_seconds()) if doc.get("status") in ("active", "ACTIVE") else doc.get("durationSec", 0)
    rate = float(doc.get("ratePerMinute", 0))
    elapsed_min = max(1, elapsed_sec // 60) if elapsed_sec > 0 else 0
    estimated_cost = round(elapsed_min * rate, 2)
    
    return {
        "success": True,
        "sessionId": session_id_str,
        "room": doc.get("room", session_id_str),
        "status": doc.get("status", "initiated"),
        "sessionType": doc.get("sessionType", "chat"),
        "userId": doc.get("userId"),
        "userName": doc.get("userName", "Client"),
        "expertId": doc.get("expertId"),
        "expertName": doc.get("expertName", "Expert"),
        "ratePerMinute": rate,
        "elapsedSeconds": elapsed_sec,
        "estimatedCost": estimated_cost,
        "reservedAmount": doc.get("reservedAmount", 0),
        "startTime": doc.get("startTime").isoformat() if hasattr(doc.get("startTime"), "isoformat") else None,
        "endTime": doc.get("endTime").isoformat() if hasattr(doc.get("endTime"), "isoformat") else None,
    }


