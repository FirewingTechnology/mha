import os
import time
import uuid
from datetime import datetime, timezone
from typing import Dict, Any
from app.utils.zego_utils import generate_zego_token, get_zego_join_url
from app.database.mongo import db
from app.database.redis_client import redis_manager
from app.services.chat_routes import sio, presence
from bson import ObjectId

ROLE_COLLECTION_MAP = {
    "counselor": "counselors",
    "psychiatrist": "psychiatrists",
    "doctor": "doctors",
    "mentor": "mentors",
    "business_coach": "business_coaches",
    "buddy": "buddies",
}

@sio.on("consultation_accept")
async def handle_consultation_accept(sid, data: Dict[str, Any]):
    req_id = (data or {}).get("requestId") or (data or {}).get("sessionId")
    if not req_id:
        return
    try:
        req = await db["consultation_requests"].find_one({"requestId": req_id})
        if req and req.get("status") == "PENDING":
            now_utc = datetime.now(timezone.utc)
            user_id = req["userId"]
            rate = float(req.get("ratePerMinute", 15.0))
            rate_paise = int(rate * 100)
            comm_percent = int(os.getenv("PLATFORM_COMMISSION_PERCENT", "15"))
            
            await db["consultation_requests"].update_one(
                {"requestId": req_id},
                {"$set": {"status": "ACCEPTED", "acceptedAt": now_utc}}
            )
            
            session_id = f"SES-{uuid.uuid4().hex[:10].upper()}"
            session_doc = {
                "_id": ObjectId(),
                "sessionId": session_id,
                "requestId": req_id,
                "userId": user_id,
                "userName": req.get("userName", "Patient"),
                "userAvatar": req.get("userAvatar", ""),
                "expertId": req.get("expertId"),
                "expertName": req.get("expertName", "Professional"),
                "expertRole": req.get("expertRole", "counselor"),
                "mode": req.get("mode", "chat"),
                "sessionType": req.get("mode", "chat"),
                "ratePerMinute": rate,
                "rateSnapshotPaise": rate_paise,
                "platformCommissionPercent": comm_percent,
                "status": "CONNECTING",
                "createdAt": now_utc,
                "startTime": now_utc,
                "connectedAt": None,
                "billingStartedAt": None,
                "durationSeconds": 0,
                "billableMinutes": 0,
                "totalAmount": 0.0,
                "totalAmountPaise": 0,
                "reconciliationStatus": "PENDING"
            }
            await db["live_sessions"].insert_one(session_doc)
            
            acc_payload = {
                "requestId": req_id,
                "sessionId": session_id,
                "session_id": session_id,
                "status": "CONNECTING",
                "userId": user_id,
                "userName": req.get("userName", "Patient"),
                "expertId": req.get("expertId"),
                "expertName": req.get("expertName", "Professional"),
                "ratePerMinute": rate,
                "rate_per_minute": rate,
                "rateSnapshotPaise": rate_paise,
                "mode": req.get("mode", "chat"),
                "sessionType": req.get("mode", "chat"),
                "startedAt": now_utc.isoformat(),
            }
            await sio.emit("consultation_accepted", acc_payload, room=f"user:{user_id}")
            await sio.emit("consultation_accepted", acc_payload, room=f"user:{req.get('expertId')}")
            await sio.emit("session.accepted", acc_payload, room=f"user:{user_id}")
            await sio.emit("session.accepted", acc_payload, room=f"user:{req.get('expertId')}")
    except Exception as e:
        print(f"Error in handle_consultation_accept: {e}")

@sio.on("session.accept")
async def handle_session_accept(sid, data: Dict[str, Any]):
    """Expert accepts the session. Begins billing & enables live chat / calls."""
    try:
        session_id = (data or {}).get("sessionId")
        if not session_id:
            raise ValueError("Missing sessionId")

        session_socket = await sio.get_session(sid)
        if not session_socket or "userId" not in session_socket:
            raise ValueError("Unauthorized")
        expert_id = session_socket["userId"]

        doc = await db["live_sessions"].find_one(
            {"_id": ObjectId(session_id)} if ObjectId.is_valid(session_id) else {"$or": [{"sessionId": session_id}, {"requestId": session_id}]}
        )
        if not doc or doc.get("status") not in ("initiated", "waiting_for_expert", "queued", "CONNECTING"):
            raise ValueError("Session cannot be accepted or is not in a waiting state")

        if doc.get("expertId") != expert_id:
            # Check if matching user alias
            user_doc = await db["users"].find_one({"_id": ObjectId(expert_id)}) if ObjectId.is_valid(expert_id) else None
            if not user_doc or str(user_doc.get("_id")) != str(doc.get("expertId")):
                raise ValueError("Forbidden: Not the assigned expert")

        session_type = doc.get("sessionType", "chat")
        now_utc = datetime.now(timezone.utc)
        user_id = doc["userId"]
        rate_per_min = float(doc.get("ratePerMinute", 0))

        # Generate Zego Tokens only for voice/video
        app_id = os.getenv("ZEGO_APP_ID")
        caller_token = generate_zego_token(user_id) if session_type in ("voice", "video") else None
        callee_token = generate_zego_token(expert_id) if session_type in ("voice", "video") else None
        join_url = get_zego_join_url(session_id) if session_type in ("voice", "video") else None

        # Update Session
        await db["live_sessions"].update_one(
            {"_id": doc["_id"]},
            {
                "$set": {
                    "status": "active",
                    "acceptedAt": now_utc,
                    "billingStartedAt": now_utc,
                    "startTime": now_utc,
                    "zegoAppId": app_id,
                    "zegoCallerToken": caller_token,
                    "zegoCalleeToken": callee_token,
                    "updatedAt": now_utc,
                }
            }
        )

        # Set Expert Availability to IN_CHAT or IN_CALL
        expert_status = "in_chat" if session_type == "chat" else "in_call"
        await presence.set_status(expert_id, expert_status)
        await presence.set_status(str(doc.get("expertId")), expert_status)
        
        expert_coll = ROLE_COLLECTION_MAP.get(doc.get("expertRole", "counselors"), "counselors")
        try:
            await db[expert_coll].update_one(
                {"$or": [{"_id": ObjectId(doc["expertId"])}, {"_id": doc["expertId"]}, {"userId": doc["expertId"]}]},
                {"$set": {"liveStatus": expert_status, "status": expert_status, "availability": expert_status}}
            )
        except Exception:
            pass

        accept_payload = {
            "sessionId": session_id,
            "session_id": session_id,
            "room": session_id,
            "status": "active",
            "sessionType": session_type,
            "session_type": session_type,
            "ratePerMinute": rate_per_min,
            "rate_per_minute": rate_per_min,
            "startedAt": now_utc.isoformat(),
            "userId": user_id,
            "userName": doc.get("userName", "Client"),
            "expertId": doc.get("expertId"),
            "expertName": doc.get("expertName", "Expert"),
            "zegoAppId": app_id,
            "token": caller_token,
            "joinUrl": join_url,
        }

        # Notify User
        await sio.emit("session.accepted", accept_payload, room=f"user:{user_id}")

        # Notify Expert
        expert_accept_payload = dict(accept_payload)
        expert_accept_payload["token"] = callee_token
        await sio.emit("session.accepted", expert_accept_payload, room=f"user:{expert_id}")
        await sio.emit("session.accepted", expert_accept_payload, to=sid)
        
    except Exception as e:
        await sio.emit("session.error", {"context": "accept", "error": str(e)}, to=sid)

@sio.on("session.heartbeat")
async def handle_session_heartbeat(sid, data: Dict[str, Any]):
    """Client sends a heartbeat every 15s."""
    try:
        session_id = (data or {}).get("sessionId")
        if not session_id:
            return

        session_socket = await sio.get_session(sid)
        if not session_socket or "userId" not in session_socket:
            return
        user_id = session_socket["userId"]

        redis = await redis_manager.get_client()
        if redis:
            now_ts = datetime.now(timezone.utc).timestamp()
            await redis.hset(f"heartbeat:{session_id}", user_id, str(now_ts))
            # Set expiry on heartbeat hash for cleanup
            await redis.expire(f"heartbeat:{session_id}", 3600)
    except Exception:
        pass

@sio.on("session.end")
async def handle_session_end(sid, data: Dict[str, Any]):
    """Either party ends the session explicitly."""
    try:
        session_id = (data or {}).get("sessionId")
        if not session_id:
            return

        session_socket = await sio.get_session(sid)
        if not session_socket or "userId" not in session_socket:
            return
        user_id = session_socket["userId"]

        doc = await db["live_sessions"].find_one(
            {"_id": ObjectId(session_id)} if ObjectId.is_valid(session_id) else {"$or": [{"sessionId": session_id}, {"requestId": session_id}]}
        )
        if not doc or doc.get("status") not in ("active", "ACTIVE", "reconnecting", "RECONNECTING", "initiated", "waiting_for_expert", "CONNECTING"):
            return

        # Trigger termination
        from app.services.ping_engine import terminate_session
        reason = "user_ended" if user_id == doc.get("userId") else "expert_ended"
        await terminate_session(session_id, reason)

    except Exception as e:
        await sio.emit("session.error", {"context": "end", "error": str(e)}, to=sid)

@sio.on("session.reject")
async def handle_session_reject(sid, data: Dict[str, Any]):
    """Expert rejects the session."""
    try:
        session_id = (data or {}).get("sessionId")
        session_socket = await sio.get_session(sid)
        if not session_socket:
            return
            
        expert_id = session_socket.get("userId")
        doc = await db["live_sessions"].find_one(
            {"_id": ObjectId(session_id)} if ObjectId.is_valid(session_id) else {"$or": [{"sessionId": session_id}, {"requestId": session_id}]}
        )
        if not doc:
            return
            
        if doc.get("status") in ("initiated", "waiting_for_expert", "queued", "CONNECTING"):
            await db["live_sessions"].update_one(
                {"_id": doc["_id"]},
                {"$set": {"status": "rejected", "endTime": datetime.now(timezone.utc)}}
            )
            
            # Release hold
            if doc.get("walletHoldId"):
                from app.services.wallet_service import release_wallet_hold
                await release_wallet_hold(doc["walletHoldId"], "Expert Rejected Session")
                
            await sio.emit("session.ended", {"sessionId": session_id, "reason": "expert_rejected"}, room=f"user:{doc['userId']}")
            await sio.emit("session.rejected", {"sessionId": session_id, "reason": "Expert is unavailable right now."}, room=f"user:{doc['userId']}")
            
            # Reset expert status to online
            await presence.set_status(expert_id, "online")
            
            # Pop Queue if exists
            redis = await redis_manager.get_client()
            if redis:
                queue_key = f"queue:{expert_id}"
                next_user = await redis.zpopmin(queue_key)
                if next_user:
                    next_user_id = next_user[0][0].decode("utf-8")
                    await sio.emit("queue.updated", {"status": "your_turn"}, room=f"user:{next_user_id}")

    except Exception as e:
        await sio.emit("session.error", {"context": "reject", "error": str(e)}, to=sid)

@sio.on("session.expired")
async def handle_session_expired(sid, data: Dict[str, Any]):
    """Request timeout without expert response."""
    try:
        session_id = (data or {}).get("sessionId")
        if not session_id:
            return
        doc = await db["live_sessions"].find_one(
            {"_id": ObjectId(session_id)} if ObjectId.is_valid(session_id) else {"$or": [{"sessionId": session_id}, {"requestId": session_id}]}
        )
        if doc and doc.get("status") in ("initiated", "waiting_for_expert", "queued", "CONNECTING"):
            await db["live_sessions"].update_one(
                {"_id": doc["_id"]},
                {"$set": {"status": "expired", "endTime": datetime.now(timezone.utc)}}
            )
            if doc.get("walletHoldId"):
                from app.services.wallet_service import release_wallet_hold
                await release_wallet_hold(doc["walletHoldId"], "Session Request Expired")
            await sio.emit("session.ended", {"sessionId": session_id, "reason": "expired"}, room=f"user:{doc['userId']}")
            await sio.emit("session.expired", {"sessionId": session_id, "reason": "Expert could not respond in time."}, room=f"user:{doc['userId']}")
    except Exception:
        pass
