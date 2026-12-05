# app/services/chat_routes.py
# ============================================================
# HORIZONTALLY SCALABLE — all shared state lives in Redis
# ============================================================
import os
import uuid
import time
import logging
from datetime import datetime, timedelta
from typing import Optional, Literal, List, Any, Dict
import asyncio

import socketio
from bson import ObjectId
from pydantic import BaseModel, Field, ValidationError

from app.database.mongo import db, chat_collection
from app.database.redis_client import redis_manager, RedisClient
from app.services.room_routes import get_or_create_room

logger = logging.getLogger("chat_routes")

# =============================================================
# Socket.IO — In-Memory default, Redis pub/sub if enabled
# =============================================================
# AsyncRedisManager routes emit() calls through Redis pub/sub if ENABLE_REDIS_SOCKETIO=true.
# Default is in-memory manager which runs with 0 errors and 0 latency in single-instance dev/prod.
enable_redis_sio = os.getenv("ENABLE_REDIS_SOCKETIO", "false").lower() in ("true", "1", "yes")
client_mgr = None
if enable_redis_sio:
    try:
        client_mgr = socketio.AsyncRedisManager(RedisClient.get_socketio_url())
    except Exception as e:
        print(f"[SIO] Failed to init Redis client manager: {e}, using default in-memory manager")
        client_mgr = None

sio = socketio.AsyncServer(
    async_mode="asgi",
    client_manager=client_mgr,
    cors_allowed_origins="*",
    logger=False,           # disable verbose engine.io noise in production
    engineio_logger=False,
    ping_timeout=60,
    ping_interval=25,
)

socket_app = socketio.ASGIApp(
    sio,
    socketio_path="",
    static_files={},
    on_startup=lambda: print(f"[SIO] Socket.IO server started ({'Redis-backed' if client_mgr else 'In-Memory'})"),
    on_shutdown=lambda: print("[SIO] Socket.IO server shutdown"),
)

# =============================================================
# Role ↔ Collection Mapping
# =============================================================
ROLE_COLLECTIONS = {
    "user": ("patients", "patientId"),
    "patient": ("patients", "patientId"),
    "patients": ("patients", "patientId"),
    "client": ("patients", "patientId"),
    "psychiatrist": ("psychiatrists", "psychiatristId"),
    "psychiatrists": ("psychiatrists", "psychiatristId"),
    "doctor": ("psychiatrists", "doctorId"),
    "doctors": ("psychiatrists", "doctorId"),
    "counselor": ("counselors", "counselorId"),
    "counselors": ("counselors", "counselorId"),
    "therapist": ("counselors", "counselorId"),
    "mentor": ("mentors", "mentorId"),
    "mentors": ("mentors", "mentorId"),
    "buddy": ("buddies", "buddyId"),
    "buddies": ("buddies", "buddyId"),
    "business_coach": ("business_coaches", "businessCoachId"),
    "business_coaches": ("business_coaches", "businessCoachId"),
}

COLLECTION_ROLE = {
    "patients": "user",
    "psychiatrists": "psychiatrist",
    "counselors": "counselor",
}

calls_collection = db["calls"]

# =============================================================
# PresenceStore — backed by Redis with in-memory fallback
# =============================================================
PRESENCE_TTL = 90   # seconds
TYPING_TTL   = 2    # seconds

# In-memory fallback stores when Redis is not running
_mem_presence: Dict[str, dict] = {}
_mem_session: Dict[str, str] = {}
_mem_heartbeat: Dict[str, datetime] = {}

class PresenceStore:
    """Presence/session state backed by Redis with in-memory fallback."""

    @staticmethod
    async def _r():
        try:
            if await redis_manager.is_healthy():
                return await redis_manager.get_client()
        except Exception:
            pass
        return None

    # ------------------------------------------------------------------
    # Connect / Disconnect
    # ------------------------------------------------------------------
    @classmethod
    async def set_online(cls, user_id: str, sid: str, role: str) -> None:
        now = datetime.utcnow().isoformat()
        _mem_session[sid] = user_id
        _mem_presence[user_id] = {
            "status": "online",
            "role": role,
            "last_seen": now,
            "sid": sid,
        }
        try:
            r = await cls._r()
            if r:
                pipe = r.pipeline()
                pipe.hset(f"presence:{user_id}", mapping={
                    "status": "online",
                    "role": role,
                    "last_seen": now,
                    "sid": sid,
                })
                pipe.expire(f"presence:{user_id}", PRESENCE_TTL)
                pipe.sadd(f"sids:{user_id}", sid)
                pipe.expire(f"sids:{user_id}", PRESENCE_TTL)
                pipe.set(f"session:{sid}", user_id, ex=PRESENCE_TTL)
                pipe.delete(f"reconnect_guard:{user_id}")
                await pipe.execute()
        except Exception:
            pass

    @classmethod
    async def set_offline(cls, user_id: str, sid: str) -> None:
        """Remove this sid; mark offline only when no sids remain."""
        _mem_session.pop(sid, None)
        now = datetime.utcnow().isoformat()
        _mem_presence[user_id] = {
            "status": "offline",
            "last_seen": now,
        }
        try:
            r = await cls._r()
            if r:
                pipe = r.pipeline()
                pipe.srem(f"sids:{user_id}", sid)
                pipe.delete(f"session:{sid}")
                await pipe.execute()

                remaining = await r.scard(f"sids:{user_id}")
                if remaining == 0:
                    await r.hset(f"presence:{user_id}", mapping={
                        "status": "offline",
                        "last_seen": now,
                    })
                    await r.expire(f"presence:{user_id}", PRESENCE_TTL)
                    await r.set(f"reconnect_guard:{user_id}", "1", ex=30)
        except Exception:
            pass

    @classmethod
    async def refresh_ttl(cls, user_id: str, sid: str) -> None:
        try:
            r = await cls._r()
            if r:
                pipe = r.pipeline()
                pipe.expire(f"presence:{user_id}", PRESENCE_TTL)
                pipe.expire(f"sids:{user_id}", PRESENCE_TTL)
                pipe.expire(f"session:{sid}", PRESENCE_TTL)
                await pipe.execute()
        except Exception:
            pass

    @classmethod
    async def set_call_heartbeat(cls, call_id: str, user_id: str) -> None:
        _mem_heartbeat[f"{call_id}:{user_id}"] = datetime.utcnow()
        try:
            r = await cls._r()
            if r:
                now = datetime.utcnow().isoformat()
                await r.set(f"heartbeat:{call_id}:{user_id}", now, ex=90)
        except Exception:
            pass

    @classmethod
    async def get_call_heartbeat(cls, call_id: str, user_id: str) -> Optional[datetime]:
        try:
            r = await cls._r()
            if r:
                val = await r.get(f"heartbeat:{call_id}:{user_id}")
                if val:
                    return datetime.fromisoformat(val)
        except Exception:
            pass
        return _mem_heartbeat.get(f"{call_id}:{user_id}", datetime.utcnow())

    # ------------------------------------------------------------------
    # Reads
    # ------------------------------------------------------------------
    @classmethod
    async def get_user_id(cls, sid: str) -> Optional[str]:
        try:
            r = await cls._r()
            if r:
                uid = await r.get(f"session:{sid}")
                if uid:
                    return uid
        except Exception:
            pass
        return _mem_session.get(sid)

    @classmethod
    async def is_online(cls, user_id: str) -> bool:
        try:
            r = await cls._r()
            if r:
                status = await r.hget(f"presence:{user_id}", "status")
                if status is not None:
                    return status == "online"
        except Exception:
            pass

        # Fallback: check Mongo counselors
        c = await db["counselors"].find_one({"$or": [{"userId": user_id}, {"counselorId": user_id}]})
        if c and c.get("liveStatus") in ["online", "available"]:
            return True
        return False

    @classmethod
    async def get_status(cls, user_id: str) -> dict:
        try:
            r = await cls._r()
            if r:
                data = await r.hgetall(f"presence:{user_id}")
                if data:
                    return {
                        "status": data.get("status", "offline"),
                        "lastSeen": data.get("last_seen"),
                        "isOnline": data.get("status") == "online",
                    }
        except Exception:
            pass

        # Fallback: check Mongo counselors
        c = await db["counselors"].find_one({"$or": [{"userId": user_id}, {"counselorId": user_id}]})
        if c:
            st = c.get("liveStatus") or c.get("status") or "offline"
            return {
                "status": st,
                "lastSeen": None,
                "isOnline": st in ["online", "available"],
            }
        return {"status": "offline", "last_seen": None, "isOnline": False}

    @classmethod
    async def set_status(cls, user_id: str, new_status: str) -> None:
        role = ""
        try:
            r = await cls._r()
            if r:
                presence_data = await r.hgetall(f"presence:{user_id}")
                role = presence_data.get("role", "")
                await r.hset(f"presence:{user_id}", mapping={
                    "status": new_status,
                    "last_seen": datetime.utcnow().isoformat(),
                })
        except Exception:
            pass
        
        # Sync to MongoDB for Discovery API
        await db["counselors"].update_many(
            {"$or": [{"userId": user_id}, {"counselorId": user_id}]},
            {"$set": {"liveStatus": new_status, "status": new_status}}
        )

    # ------------------------------------------------------------------
    # Typing (Redis NX+EX — zero server-side bookkeeping)
    # ------------------------------------------------------------------
    @classmethod
    async def try_emit_typing(cls, user_id: str, room_id: str) -> bool:
        """Returns True if the cooldown window is clear and we should emit."""
        r = await cls._r()
        if r is None:
            return True  # degrade gracefully
        key = f"typing:{user_id}:{room_id}"
        # SET NX EX 2 — succeeds only if key did NOT exist
        result = await r.set(key, "1", nx=True, ex=TYPING_TTL)
        return result is True  # True = lock acquired = emit allowed

    @classmethod
    async def clear_typing(cls, user_id: str, room_id: str) -> None:
        r = await cls._r()
        if r is None:
            return
        await r.delete(f"typing:{user_id}:{room_id}")

    # ------------------------------------------------------------------
    # Reconnect guard
    # ------------------------------------------------------------------
    @classmethod
    async def reconnect_guard_exists(cls, user_id: str) -> bool:
        r = await cls._r()
        if r is None:
            return False
        result = await r.exists(f"reconnect_guard:{user_id}")
        return result > 0

    @classmethod
    async def clear_reconnect_guard(cls, user_id: str) -> None:
        r = await cls._r()
        if r is None:
            return
        await r.delete(f"reconnect_guard:{user_id}")


presence = PresenceStore()

# =============================================================
# Billing constants
# =============================================================
PER_MINUTE_CHARGE       = 5.0
COMMISSION_RATE         = 0.10
PLATFORM_WALLET_USERID  = "platform"
CHAT_MESSAGE_CHARGE     = 2.0
CHAT_FREE_MESSAGES      = 5

# =============================================================
# Helpers
# =============================================================
def _iso(dt: Optional[datetime]) -> Optional[str]:
    return dt.isoformat() + "Z" if isinstance(dt, datetime) else None


async def _get_socket_user(sid: str, data: dict = None) -> dict:
    session = await sio.get_session(sid) or {}
    if "userId" in session and session["userId"]:
        return session

    d = data or {}
    user_id = d.get("senderId") or d.get("sender_id") or d.get("userId") or d.get("user_id") or d.get("readerId") or d.get("recipientId")
    role = d.get("senderRole") or d.get("sender_role") or d.get("role") or "user"
    
    if user_id:
        user_id_str = str(user_id)
        session = {"userId": user_id_str, "role": role}
        await sio.save_session(sid, session)
        await sio.enter_room(sid, f"user:{user_id_str}")
        await sio.enter_room(sid, user_id_str)
        try:
            from app.services.wallet_service import get_user_id_aliases
            for alt in await get_user_id_aliases(user_id_str):
                if alt:
                    await sio.enter_room(sid, f"user:{alt}")
                    await sio.enter_room(sid, str(alt))
        except Exception:
            pass
        return session

    raise ValueError("Unauthorized: missing user session")


async def _join_personal_room_if_needed(sid: str, user_id: str):
    await sio.enter_room(sid, f"user:{user_id}")
    await sio.enter_room(sid, str(user_id))


async def _emit_error(sid: str, context: str, error: Any):
    logger.warning(f"[SOCKET ERROR] context={context} error={error}")
    await sio.emit("error", {"context": context, "error": str(error)}, to=sid)


async def _get_user_role(user_id: str) -> str:
    if not user_id:
        return "user"
    q_id = ObjectId(user_id) if ObjectId.is_valid(user_id) else user_id
    query = {"$or": [{"patientId": user_id}, {"userId": user_id}, {"_id": q_id}]}
    patient = await db["patients"].find_one(query)
    if patient:
        return "user"
    query_psych = {"$or": [{"psychiatristId": user_id}, {"doctorId": user_id}, {"userId": user_id}, {"_id": q_id}]}
    psychiatrist = await db["psychiatrists"].find_one(query_psych)
    if psychiatrist:
        return "psychiatrist"
    query_coun = {"$or": [{"counselorId": user_id}, {"userId": user_id}, {"_id": q_id}]}
    counselor = await db["counselors"].find_one(query_coun)
    if counselor:
        return "counselor"
    return "user"


async def _get_user_doc(user_id: str, role: str) -> Optional[dict]:
    if not user_id:
        return None
    q_id = ObjectId(user_id) if ObjectId.is_valid(user_id) else user_id
    if role == "user":
        return await db["patients"].find_one({"$or": [{"patientId": user_id}, {"userId": user_id}, {"_id": q_id}]})
    elif role == "psychiatrist":
        return await db["psychiatrists"].find_one({"$or": [{"psychiatristId": user_id}, {"doctorId": user_id}, {"userId": user_id}, {"_id": q_id}]})
    elif role == "counselor":
        return await db["counselors"].find_one({"$or": [{"counselorId": user_id}, {"userId": user_id}, {"_id": q_id}]})
    return None


def convert_objectid_to_str(obj):
    if isinstance(obj, dict):
        return {k: convert_objectid_to_str(v) for k, v in obj.items()}
    elif isinstance(obj, list):
        return [convert_objectid_to_str(i) for i in obj]
    elif isinstance(obj, ObjectId):
        return str(obj)
    return obj


def _call_doc_to_public(d: dict) -> dict:
    return {
        "sessionId":     d.get("sessionId"),
        "callerId":      d.get("callerId"),
        "callerRole":    d.get("callerRole"),
        "calleeId":      d.get("calleeId"),
        "calleeRole":    d.get("calleeRole"),
        "callType":      d.get("callType"),
        "status":        d.get("status"),
        "durationSec":   int(d.get("durationSec", 0)),
        "appointmentId": d.get("appointmentId"),
        "createdAt":     _iso(d.get("createdAt")),
        "updatedAt":     _iso(d.get("updatedAt")),
    }


async def mark_messages_delivered(room_id: str, receiver_id: str):
    await chat_collection.update_many(
        {"room_id": room_id, "receiver_id": receiver_id, "delivered": False},
        {"$set": {"delivered": True}},
    )


def make_json_safe(obj):
    if isinstance(obj, datetime):
        return obj.isoformat()
    if isinstance(obj, ObjectId):
        return str(obj)
    if isinstance(obj, list):
        return [make_json_safe(item) for item in obj]
    if isinstance(obj, dict):
        return {k: make_json_safe(v) for k, v in obj.items()}
    return obj


def serialize_user(user: dict, role_hint: str = None) -> dict:
    u = dict(user)
    id_map = {"patient": "patientId", "psychiatrist": "psychiatristId", "counselor": "counselorId"}
    user_id  = u.get(id_map.get(role_hint, "_id")) or str(u.get("_id"))
    full_name = (u.get("firstName", "") + " " + u.get("lastName", "")).strip() or u.get("username") or u.get("email")
    serialized = {
        "id":           user_id,
        "username":     u.get("username") or full_name,
        "fullName":     full_name,
        "email":        u.get("email"),
        "role":         role_hint or u.get("role", ""),
        "profilePhoto": u.get("profilePhoto"),
    }
    if role_hint in id_map:
        serialized[id_map[role_hint]] = user_id
    return serialized


async def find_user_by_id_any(user_id: str) -> Optional[dict]:
    search_fields = {
        "patients":      ["code", "patientId"],
        "psychiatrists": ["code", "psychiatristId"],
        "counselors":    ["code", "counselorId"],
    }
    for coll_name, fields in search_fields.items():
        collection = db[coll_name]
        for field in fields:
            query_val = ObjectId(user_id) if field == "_id" and ObjectId.is_valid(user_id) else user_id
            found = await collection.find_one({field: query_val})
            if found:
                role = COLLECTION_ROLE.get(coll_name, "")
                return serialize_user(found, role_hint=role)
    return None


async def _require_session(session_id: str, collection) -> dict:
    doc = await collection.find_one({"sessionId": session_id})
    if not doc:
        raise ValueError("Session not found")
    return doc


async def _ensure_active(user_id: str, role: str):
    coll, id_field = ROLE_COLLECTIONS[role]
    user = await db[coll].find_one({id_field: user_id}, {"isActive": 1})
    if not user or not user.get("isActive"):
        raise ValueError(f"{role.capitalize()} not active")


async def _user_online(user_id: str) -> bool:
    return await presence.is_online(user_id)


async def _user_busy(user_id: str) -> bool:
    try:
        five_minutes_ago = datetime.utcnow() - timedelta(minutes=5)
        await db["calls"].update_many(
            {
                "$or": [{"callerId": user_id}, {"calleeId": user_id}],
                "status": {"$in": ["initiated", "accepted"]},
                "createdAt": {"$lt": five_minutes_ago},
            },
            {"$set": {"status": "missed", "updatedAt": datetime.utcnow()}},
        )
        recent_time = datetime.utcnow() - timedelta(minutes=2)
        active = await db["calls"].find_one({
            "$or": [{"callerId": user_id}, {"calleeId": user_id}],
            "status": {"$in": ["initiated", "accepted"]},
            "createdAt": {"$gte": recent_time},
        })
        return active is not None
    except Exception:
        return False


async def cleanup_user_stale_calls(user_id: str):
    try:
        five_minutes_ago = datetime.utcnow() - timedelta(minutes=5)
        await db["calls"].update_many(
            {
                "$or": [{"callerId": user_id}, {"calleeId": user_id}],
                "status": {"$in": ["initiated", "accepted"]},
                "createdAt": {"$lt": five_minutes_ago},
            },
            {"$set": {"status": "missed", "updatedAt": datetime.utcnow()}},
        )
    except Exception:
        pass


# =============================================================
# Socket.IO Events
# =============================================================
@sio.event
async def connect(sid, environ, auth):
    try:
        auth_data = auth or {}
        user_id = auth_data.get("userId") or auth_data.get("user_id")
        role = auth_data.get("role")
        token = auth_data.get("token") or auth_data.get("accessToken") or auth_data.get("authorization")

        # Parse query string if present
        if "QUERY_STRING" in environ:
            from urllib.parse import parse_qs
            qs = parse_qs(environ.get("QUERY_STRING", ""))
            if not user_id:
                user_id = qs.get("userId", [None])[0] or qs.get("user_id", [None])[0]
            if not role:
                role = qs.get("role", [None])[0]
            if not token:
                token = qs.get("token", [None])[0] or qs.get("authorization", [None])[0]

        # Extract HTTP Authorization header if present
        if not token and "HTTP_AUTHORIZATION" in environ:
            token = environ.get("HTTP_AUTHORIZATION", "")

        # Attempt to decode token if user_id or role missing
        if token and (not user_id or not role):
            try:
                from app.utils.jwt_tokens import decrypt_token
                clean_token = token.replace("Bearer ", "").strip()
                payload = decrypt_token(clean_token)
                if payload:
                    user_id = user_id or payload.get("userId") or payload.get("sub") or payload.get("id")
                    role = role or payload.get("role")
            except Exception:
                pass

        if not user_id:
            logger.warning(f"Rejected unauthenticated Socket.IO connection sid={sid}")
            return False

        role = role or "user"
        coll_info = ROLE_COLLECTIONS.get(role)
        alt_ids = []
        if coll_info:
            coll_name, id_field = coll_info
            try:
                q_id = ObjectId(user_id)
            except Exception:
                q_id = user_id
            user = await db[coll_name].find_one({"$or": [{id_field: user_id}, {"_id": q_id}, {"userId": user_id}]})
            if user:
                if user.get(id_field) and str(user.get(id_field)) != user_id:
                    alt_ids.append(str(user.get(id_field)))
                if user.get("_id") and str(user.get("_id")) != user_id:
                    alt_ids.append(str(user.get("_id")))

        await sio.save_session(sid, {"userId": user_id, "role": role})
        await sio.enter_room(sid, f"user:{user_id}")
        await sio.enter_room(sid, user_id)

        try:
            from app.services.wallet_service import get_user_id_aliases
            all_aliases = await get_user_id_aliases(user_id)
            for alt in set(alt_ids + all_aliases):
                if alt:
                    await sio.enter_room(sid, f"user:{alt}")
                    await sio.enter_room(sid, alt)
                    await presence.set_online(alt, sid, role)
        except Exception:
            for alt in alt_ids:
                if alt:
                    await sio.enter_room(sid, f"user:{alt}")
                    await sio.enter_room(sid, alt)
                    await presence.set_online(alt, sid, role)

        normalized_role = "user" if role in ["user", "patient"] else "professional"
        logger.info(f"[SOCKET CONNECT] userId={user_id} role={normalized_role} socketId={sid}")
        print(f"[SOCKET CONNECT] userId={user_id} role={normalized_role} socketId={sid}")

        # Was user previously offline?
        was_offline = not await presence.is_online(user_id)

        # Persist presence in Redis
        await presence.set_online(user_id, sid, role)

        # Stale-call sweep
        await cleanup_user_stale_calls(user_id)

        # Broadcast online status
        await sio.emit("user_status", {
            "userId":   user_id,
            "status":   "online",
            "lastSeen": datetime.utcnow().isoformat(),
        }, skip_sid=sid)

        # On reconnection, notify client of any active calls
        if was_offline:
            try:
                active_calls = await db["calls"].find({
                    "$or": [{"callerId": user_id}, {"calleeId": user_id}],
                    "status": {"$in": ["initiated", "accepted"]},
                }).to_list(length=None)
                for call in active_calls:
                    await sio.emit("call_reconnect", {
                        "sessionId": call.get("sessionId"),
                        "status":    call.get("status"),
                        "callerId":  call.get("callerId"),
                        "calleeId":  call.get("calleeId"),
                    }, to=sid)
            except Exception:
                pass

        return True
    except Exception:
        return True


@sio.event
async def disconnect(sid):
    user_id = await presence.get_user_id(sid)
    if not user_id:
        return

    # Mark offline in Redis (clears this sid from the set)
    await presence.set_offline(user_id, sid)

    # Broadcast offline status
    await sio.emit("user_status", {
        "userId":   user_id,
        "status":   "offline",
        "lastSeen": datetime.utcnow().isoformat(),
    })

    # Schedule call cleanup — Redis guard prevents premature cleanup on reconnect
    asyncio.create_task(delayed_call_cleanup(user_id))


async def delayed_call_cleanup(user_id: str):
    """Clean up active calls after 30 s, but only if user has NOT reconnected.
    The reconnect_guard key is deleted by set_online() on reconnect."""
    await asyncio.sleep(30)

    # If guard key is gone, user reconnected — skip cleanup
    if not await presence.reconnect_guard_exists(user_id):
        return

    try:
        # 1. Clean up active calls
        active_calls = await db["calls"].find({
            "$or": [{"callerId": user_id}, {"calleeId": user_id}],
            "status": {"$in": ["initiated", "accepted"]},
        }).to_list(length=None)

        for call in active_calls:
            session_id = call.get("sessionId")
            caller_id  = call.get("callerId")
            callee_id  = call.get("calleeId")

            await calls_collection.update_one(
                {"sessionId": session_id},
                {"$set": {"status": "dropped", "updatedAt": datetime.utcnow()}},
            )
            other_user = callee_id if caller_id == user_id else caller_id
            await sio.emit("call_end", {
                "sessionId": session_id,
                "status":    "dropped",
                "reason":    "User disconnected (30 s timeout)",
            }, room=f"user:{other_user}")
            
        # 2. Clean up Queue presence
        redis = await redis_manager.get_client()
        if redis:
            async for key in redis.scan_iter("queue:*"):
                await redis.zrem(key, user_id)
                
            # If the disconnected user is an expert, clear their entire queue
            expert_queue_key = f"queue:{user_id}"
            await redis.delete(expert_queue_key)
            
    except Exception:
        pass


# =============================================================
# Online Status Events
# =============================================================
@sio.on("get_user_status")
async def get_user_status(sid, data):
    try:
        user_ids    = (data or {}).get("userIds", [])
        status_info = {}
        for uid in user_ids:
            status_info[uid] = await presence.get_status(uid)
        await sio.emit("user_status_response", status_info, to=sid)
    except Exception as e:
        await _emit_error(sid, "get_user_status", e)


@sio.on("update_status")
async def update_status(sid, data):
    try:
        session    = await _get_socket_user(sid)
        user_id    = session["userId"]
        new_status = (data or {}).get("status", "online")
        await presence.set_status(user_id, new_status)
        await sio.emit("user_status", {
            "userId":   user_id,
            "status":   new_status,
            "lastSeen": datetime.utcnow().isoformat(),
        }, skip_sid=sid)
    except Exception as e:
        await _emit_error(sid, "update_status", e)


# =============================================================
# Chat Events
# =============================================================
@sio.on("join_consultation")
async def join_consultation(sid, data):
    try:
        session_id = (data or {}).get("sessionId") or (data or {}).get("session_id") or (data or {}).get("roomId")
        if not session_id:
            raise ValueError("Missing sessionId in join_consultation")
        
        try:
            session = await _get_socket_user(sid, data)
            user_id = session.get("userId", "anonymous")
            raw_role = session.get("role", "user")
        except Exception:
            user_id = (data or {}).get("userId") or (data or {}).get("senderId") or "anonymous"
            raw_role = "user"
            
        normalized_role = "user" if raw_role in ["user", "patient"] else "professional"
        
        clean_sid = str(session_id).replace("consultation:", "")
        room = f"consultation:{clean_sid}"
        await sio.enter_room(sid, room)
        await sio.enter_room(sid, clean_sid)
        
        logger.info(f"[CONSULTATION JOIN] userId={user_id} role={normalized_role} sessionId={clean_sid} room={room}")
        print(f"[CONSULTATION JOIN] userId={user_id} role={normalized_role} sessionId={clean_sid} room={room}")
        
        await sio.emit("consultation_joined", {
            "sessionId": clean_sid,
            "room": room,
            "userId": user_id,
            "role": normalized_role,
        }, to=sid)
    except Exception as e:
        await _emit_error(sid, "join_consultation", e)


@sio.on("join_room")
@sio.on("join")
async def join_room(sid, data):
    try:
        try:
            session = await _get_socket_user(sid, data)
            user_id = session.get("userId", "anonymous")
        except Exception:
            user_id = (data or {}).get("userId") or (data or {}).get("senderId") or "anonymous"
            
        room_id = (data or {}).get("roomId") or (data or {}).get("room_id") or (data or {}).get("room")
        other_user_id = (data or {}).get("other_user_id") or (data or {}).get("otherUserId")

        if room_id:
            clean_r = str(room_id).replace("consultation:", "")
            await sio.enter_room(sid, clean_r)
            await sio.enter_room(sid, f"consultation:{clean_r}")
            await sio.emit("room_joined", {"roomId": clean_r, "userId": user_id}, to=sid)
            await sio.emit("user_joined", {"roomId": clean_r, "userId": user_id}, room=clean_r, skip_sid=sid)
        elif other_user_id:
            room_id = str(await get_or_create_room(user_id, other_user_id))
            await sio.enter_room(sid, room_id)
            await sio.emit("room_joined", {"roomId": room_id, "userId": user_id}, to=sid)
            await sio.emit("user_joined", {"roomId": room_id, "userId": user_id}, room=room_id, skip_sid=sid)
        else:
            raise ValueError("Missing roomId or other_user_id")
    except Exception as e:
        await _emit_error(sid, "join_room", e)


# =============================================================
# Canonical Message Serialization Helper
# =============================================================
def serialize_canonical_message(doc: dict) -> dict:
    """Produces the unified Astrotalk-compliant JSON message payload."""
    if not doc:
        return {}

    msg_id = doc.get("message_id") or doc.get("messageId") or str(doc.get("_id", ""))
    client_msg_id = doc.get("client_message_id") or doc.get("clientMessageId") or msg_id
    session_id = doc.get("session_id") or doc.get("sessionId") or doc.get("room_id") or doc.get("roomId") or ""
    sender_id = str(doc.get("sender_id") or doc.get("senderId") or "")
    sender_role = doc.get("sender_role") or doc.get("senderRole") or "user"
    receiver_id = str(doc.get("receiver_id") or doc.get("receiverId") or "")
    receiver_role = doc.get("receiver_role") or doc.get("receiverRole") or "professional"
    text = doc.get("message") or doc.get("text") or doc.get("content") or ""
    msg_type = doc.get("type", "text")
    is_delivered = bool(doc.get("delivered", False))
    is_read = bool(doc.get("read", False))
    status = doc.get("status", "sent")

    created_at = doc.get("created_at") or doc.get("createdAt") or doc.get("timestamp") or datetime.utcnow()
    server_ts = doc.get("server_timestamp") or doc.get("serverTimestamp") or doc.get("timestamp") or datetime.utcnow()
    deliv_ts = doc.get("delivered_at") or doc.get("deliveredAt")
    read_ts = doc.get("read_at") or doc.get("readAt")

    created_ts_iso = _iso(created_at)
    server_ts_iso = _iso(server_ts)
    deliv_ts_iso = _iso(deliv_ts)
    read_ts_iso = _iso(read_ts)

    return {
        "messageId": msg_id,
        "id": msg_id,
        "_id": msg_id,
        "clientMessageId": client_msg_id,
        "client_message_id": client_msg_id,
        "sessionId": session_id,
        "session_id": session_id,
        "roomId": session_id,
        "room_id": session_id,
        "senderId": sender_id,
        "sender_id": sender_id,
        "senderRole": sender_role,
        "sender_role": sender_role,
        "receiverId": receiver_id,
        "receiver_id": receiver_id,
        "receiverRole": receiver_role,
        "receiver_role": receiver_role,
        "text": text,
        "message": text,
        "content": text,
        "type": msg_type,
        "createdAt": created_ts_iso,
        "serverTimestamp": server_ts_iso,
        "timestamp": server_ts_iso,
        "deliveredAt": deliv_ts_iso,
        "readAt": read_ts_iso,
        "delivered": is_delivered,
        "read": is_read,
        "status": status,
    }


@sio.on("chat_message")
@sio.on("send_message")
@sio.on("message")
async def send_message(sid, data):
    try:
        session = {}
        try:
            session = await _get_socket_user(sid, data)
        except Exception:
            session = {}

        sender_id = session.get("userId") or (data or {}).get("senderId") or (data or {}).get("sender_id") or (data or {}).get("userId")
        if not sender_id:
            raise ValueError("Missing senderId")

        raw_role = session.get("role") or (data or {}).get("senderRole") or (data or {}).get("sender_role") or "user"
        sender_role = "user" if raw_role in ["user", "patient"] else "professional"

        session_id = (data or {}).get("sessionId") or (data or {}).get("session_id") or (data or {}).get("roomId") or (data or {}).get("room_id")
        receiver_id = (data or {}).get("receiverId") or (data or {}).get("receiver_id")
        text = (data or {}).get("text") or (data or {}).get("message") or (data or {}).get("content")
        client_msg_id = (data or {}).get("clientMessageId") or (data or {}).get("client_message_id") or (data or {}).get("id") or f"msg_{int(time.time()*1000)}"
        msg_type = (data or {}).get("type", "text")

        if not text:
            raise ValueError("Missing message/text content")
        if not session_id and not receiver_id:
            raise ValueError("Missing sessionId/roomId or receiverId")

        clean_sid = str(session_id).replace("consultation:", "") if session_id else ""

        logger.info(f"[CHAT SEND] sessionId={clean_sid} senderId={sender_id} senderRole={sender_role} clientMessageId={client_msg_id} text={text}")
        print(f"[CHAT SEND] sessionId={clean_sid} senderId={sender_id} senderRole={sender_role} clientMessageId={client_msg_id} text={text}")

        # Check if this is an active live consultation session
        is_live_session = False
        live_sess = None
        if clean_sid:
            query_or = [{"sessionId": clean_sid}, {"room": clean_sid}]
            if ObjectId.is_valid(clean_sid):
                query_or.append({"_id": ObjectId(clean_sid)})
            live_sess = await db["live_sessions"].find_one({
                "$or": query_or,
                "status": {"$in": ["active", "ACTIVE", "connecting", "CONNECTING", "initiated", "IN_PROGRESS", "in_progress", "waiting_for_expert", "queued"]}
            })
            if not live_sess:
                live_sess = await db["consultation_requests"].find_one({
                    "$or": query_or,
                    "status": {"$in": ["active", "ACTIVE", "ACCEPTED", "accepted", "PENDING", "pending"]}
                })
            if live_sess:
                is_live_session = True
                if not receiver_id:
                    receiver_id = live_sess.get("expertId") if sender_role == "user" else live_sess.get("userId")

        receiver_role = await _get_user_role(receiver_id) if receiver_id else ("professional" if sender_role == "user" else "user")
        
        # Deduplication check
        if client_msg_id and clean_sid:
            existing_doc = await chat_collection.find_one({
                "$or": [{"session_id": clean_sid}, {"room_id": clean_sid}],
                "$or": [{"client_message_id": client_msg_id}, {"clientMessageId": client_msg_id}]
            })
            if existing_doc:
                canonical_existing = serialize_canonical_message(existing_doc)
                await sio.emit("chat_message_ack", {
                    "status": "sent",
                    "messageId": canonical_existing["messageId"],
                    "clientMessageId": client_msg_id,
                    "sessionId": clean_sid,
                    "serverTimestamp": canonical_existing["serverTimestamp"],
                }, to=sid)
                return

        server_now = datetime.utcnow()
        server_ts_iso = server_now.isoformat() + "Z"
        msg_id = f"MSG-{uuid.uuid4().hex[:12].upper()}"

        msg_doc = {
            "message_id": msg_id,
            "client_message_id": client_msg_id,
            "session_id": clean_sid,
            "room_id": clean_sid or session_id or "",
            "sender_id": sender_id,
            "sender_role": sender_role,
            "receiver_id": receiver_id or "",
            "receiver_role": receiver_role,
            "message": text,
            "text": text,
            "type": msg_type,
            "server_timestamp": server_now,
            "timestamp": server_now,
            "created_at": server_now,
            "delivered": False,
            "read": False,
            "status": "sent",
        }
        await chat_collection.insert_one(msg_doc)
        canonical_payload = serialize_canonical_message(msg_doc)

        # Immediate ACK to Sender
        await sio.emit("chat_message_ack", {
            "status": "sent",
            "messageId": msg_id,
            "clientMessageId": client_msg_id,
            "sessionId": clean_sid,
            "serverTimestamp": server_ts_iso,
        }, to=sid)

        event_names = ["chat_message", "new_message", "message", "consultation_message"]

        # Broadcast to consultation room
        if clean_sid:
            consultation_room = f"consultation:{clean_sid}"
            for ev in event_names:
                await sio.emit(ev, canonical_payload, room=consultation_room, skip_sid=sid)
                await sio.emit(ev, canonical_payload, room=clean_sid, skip_sid=sid)

        # Direct broadcast to all recipient aliases
        try:
            from app.services.wallet_service import get_user_id_aliases
            target_ids = set()
            if receiver_id:
                target_ids.add(str(receiver_id))
                for a in await get_user_id_aliases(str(receiver_id)):
                    if a:
                        target_ids.add(str(a))
            if live_sess:
                other_id = live_sess.get("expertId") if sender_role == "user" else live_sess.get("userId")
                if other_id:
                    target_ids.add(str(other_id))
                    for a in await get_user_id_aliases(str(other_id)):
                        if a:
                            target_ids.add(str(a))
            for tid in target_ids:
                if tid and str(tid) != str(sender_id):
                    for ev in event_names:
                        await sio.emit(ev, canonical_payload, room=f"user:{tid}", skip_sid=sid)
                        await sio.emit(ev, canonical_payload, room=str(tid), skip_sid=sid)
        except Exception:
            pass

    except Exception as e:
        await _emit_error(sid, "send_message", e)


# =============================================================
# Typing Indicators
# =============================================================
@sio.on("typing_start")
async def typing_start(sid, data):
    try:
        session_id = (data or {}).get("sessionId") or (data or {}).get("roomId")
        if not session_id:
            raise ValueError("Missing sessionId/roomId")
        try:
            session = await _get_socket_user(sid, data)
            sender_id = session.get("userId")
        except Exception:
            sender_id = (data or {}).get("senderId") or "unknown"
            
        clean_sid = str(session_id).replace("consultation:", "")

        if await presence.try_emit_typing(sender_id, clean_sid):
            payload = {
                "sessionId": clean_sid,
                "roomId": clean_sid,
                "senderId": sender_id,
                "isTyping": True,
            }
            await sio.emit("typing_start", payload, room=f"consultation:{clean_sid}", skip_sid=sid)
            await sio.emit("typing_start", payload, room=clean_sid, skip_sid=sid)
    except Exception as e:
        await _emit_error(sid, "typing_start", e)


@sio.on("typing_stop")
async def typing_stop(sid, data):
    try:
        session_id = (data or {}).get("sessionId") or (data or {}).get("roomId")
        if not session_id:
            raise ValueError("Missing sessionId/roomId")
        try:
            session = await _get_socket_user(sid, data)
            sender_id = session.get("userId")
        except Exception:
            sender_id = (data or {}).get("senderId") or "unknown"
            
        clean_sid = str(session_id).replace("consultation:", "")

        await presence.clear_typing(sender_id, clean_sid)
        payload = {
            "sessionId": clean_sid,
            "roomId": clean_sid,
            "senderId": sender_id,
            "isTyping": False,
        }
        await sio.emit("typing_stop", payload, room=f"consultation:{clean_sid}", skip_sid=sid)
        await sio.emit("typing_stop", payload, room=clean_sid, skip_sid=sid)
    except Exception as e:
        await _emit_error(sid, "typing_stop", e)


# =============================================================
# Real-Time Consultation End
# =============================================================
@sio.on("end_consultation")
async def handle_socket_end_consultation(sid, data):
    try:
        try:
            session = await _get_socket_user(sid, data)
            actor_id = session.get("userId")
            actor_role = session.get("role", "user")
        except Exception:
            actor_id = (data or {}).get("actorId") or (data or {}).get("userId")
            actor_role = (data or {}).get("actorRole") or "user"

        session_id = (data or {}).get("sessionId") or (data or {}).get("session_id") or (data or {}).get("roomId") or (data or {}).get("room_id")
        reason = (data or {}).get("reason") or "Participant ended consultation"

        if not session_id:
            return {"success": False, "error": "Missing sessionId"}

        clean_sid = str(session_id).replace("consultation:", "").replace("session:", "")
        from app.services.live_session_routes import finalize_consultation_session
        receipt = await finalize_consultation_session(
            session_id=clean_sid, reason=reason, actor_id=actor_id, actor_role=actor_role
        )
        return {"success": True, "receipt": receipt}
    except Exception as e:
        await _emit_error(sid, "end_consultation", e)
        return {"success": False, "error": str(e)}


# =============================================================
# Delivery Receipts
# =============================================================
@sio.on("message_delivered")
async def handle_message_delivered(sid, data):
    try:
        try:
            session = await _get_socket_user(sid, data)
            recipient_id = session.get("userId")
        except Exception:
            recipient_id = (data or {}).get("recipientId") or (data or {}).get("userId")

        session_id = (data or {}).get("sessionId") or (data or {}).get("session_id") or (data or {}).get("roomId") or (data or {}).get("room_id")
        raw_msg_id = (data or {}).get("messageId") or (data or {}).get("id") or (data or {}).get("_id")
        raw_msg_ids = (data or {}).get("messageIds") or []
        if raw_msg_id and raw_msg_id not in raw_msg_ids:
            raw_msg_ids.append(raw_msg_id)

        clean_sid = str(session_id).replace("consultation:", "") if session_id else ""
        now = datetime.utcnow()
        
        filter_query = {"read": {"$ne": True}}
        if clean_sid:
            filter_query["$or"] = [{"session_id": clean_sid}, {"room_id": clean_sid}]

        if raw_msg_ids:
            id_query = [{"message_id": {"$in": raw_msg_ids}}, {"client_message_id": {"$in": raw_msg_ids}}]
            filter_query["$and"] = [{"$or": id_query}]

        await chat_collection.update_many(
            filter_query,
            {"$set": {"delivered": True, "delivered_at": now, "status": "delivered"}}
        )

        delivery_payload = {
            "sessionId": clean_sid,
            "roomId": clean_sid,
            "messageIds": raw_msg_ids,
            "deliveredAt": _iso(now),
            "recipientId": recipient_id,
            "status": "delivered",
        }

        if clean_sid:
            await sio.emit("message_delivered", delivery_payload, room=f"consultation:{clean_sid}", skip_sid=sid)
            await sio.emit("message_delivered", delivery_payload, room=clean_sid, skip_sid=sid)

    except Exception as e:
        await _emit_error(sid, "message_delivered", e)


# =============================================================
# Read Receipts
# =============================================================
@sio.on("message_read")
@sio.on("mark_read")
async def handle_message_read(sid, data):
    try:
        try:
            session = await _get_socket_user(sid, data)
            reader_id = session.get("userId")
        except Exception:
            reader_id = (data or {}).get("readerId") or (data or {}).get("userId")

        session_id = (data or {}).get("sessionId") or (data or {}).get("session_id") or (data or {}).get("roomId") or (data or {}).get("room_id")
        raw_msg_id = (data or {}).get("messageId") or (data or {}).get("id") or (data or {}).get("_id")
        raw_msg_ids = (data or {}).get("messageIds") or []
        if raw_msg_id and raw_msg_id not in raw_msg_ids:
            raw_msg_ids.append(raw_msg_id)

        clean_sid = str(session_id).replace("consultation:", "") if session_id else ""
        now = datetime.utcnow()
        now_iso = _iso(now)

        filter_query = {}
        if clean_sid:
            filter_query["$or"] = [{"session_id": clean_sid}, {"room_id": clean_sid}]

        if raw_msg_ids:
            id_query = [{"message_id": {"$in": raw_msg_ids}}, {"client_message_id": {"$in": raw_msg_ids}}]
            if "$or" in filter_query:
                filter_query = {"$and": [{"$or": filter_query.pop("$or")}, {"$or": id_query}]}
            else:
                filter_query["$or"] = id_query

        if reader_id:
            filter_query["receiver_id"] = reader_id

        await chat_collection.update_many(
            filter_query,
            {"$set": {"read": True, "read_at": now, "delivered": True, "status": "read"}}
        )

        read_payload = {
            "sessionId": clean_sid,
            "roomId": clean_sid,
            "messageIds": raw_msg_ids,
            "readAt": now_iso,
            "readBy": reader_id,
            "status": "read",
        }

        if clean_sid:
            await sio.emit("message_read", read_payload, room=f"consultation:{clean_sid}", skip_sid=sid)
            await sio.emit("message_read", read_payload, room=clean_sid, skip_sid=sid)
            await sio.emit("messages_read", read_payload, room=f"consultation:{clean_sid}", skip_sid=sid)

    except Exception as e:
        await _emit_error(sid, "message_read", e)


# =============================================================
# Message History
# =============================================================
@sio.on("get_message_history")
@sio.on("get_consultation_history")
async def get_message_history(sid, data):
    try:
        session = await sio.get_session(sid)
        user_id = session["userId"]

        session_id    = (data or {}).get("sessionId") or (data or {}).get("session_id") or (data or {}).get("roomId") or (data or {}).get("room_id")
        other_user_id = (data or {}).get("other_user_id") or (data or {}).get("otherUserId")
        page          = int((data or {}).get("page", 1))
        page_size     = min(int((data or {}).get("page_size", 100)), 200)

        if session_id:
            clean_sid = str(session_id).replace("consultation:", "")
            room_id = clean_sid
            query = {"$or": [
                {"session_id": clean_sid},
                {"session_id": str(session_id)},
                {"room_id": clean_sid},
                {"room_id": str(session_id)},
            ]}
        elif other_user_id:
            room_id = str(await get_or_create_room(user_id, other_user_id))
            query  = {"$or": [
                {"sender_id": user_id,       "receiver_id": other_user_id},
                {"sender_id": other_user_id, "receiver_id": user_id},
                {"room_id": room_id},
            ]}
        else:
            raise ValueError("Missing sessionId/roomId or other_user_id")

        skip = (page - 1) * page_size
        cursor = chat_collection.find(query).sort("timestamp", 1).skip(skip).limit(page_size)
        total  = await chat_collection.count_documents(query)

        messages = []
        async for msg in cursor:
            canonical = serialize_canonical_message(msg)
            messages.append(canonical)

        response_payload = {
            "roomId":   room_id,
            "sessionId": room_id,
            "messages": messages,
            "pagination": {
                "total":       total,
                "page":        page,
                "page_size":   page_size,
                "total_pages": (total + page_size - 1) // page_size,
            },
        }

        logger.info(f"[CHAT HISTORY] sessionId={room_id} count={len(messages)}")
        await sio.emit("message_history", make_json_safe(response_payload), to=sid)
        await sio.emit("consultation_history", make_json_safe(response_payload), to=sid)

    except Exception as e:
        logger.error(f"[GET HISTORY ERROR] {e}")
        await sio.emit("error", {"error": str(e)}, to=sid)


# =============================================================
# Conversations
# =============================================================
@sio.on("get_conversations")
async def get_conversations(sid):
    try:
        session = await sio.get_session(sid)
        user_id = session["userId"]

        pipeline = [
            {"$match": {"$or": [{"sender_id": user_id}, {"receiver_id": user_id}]}},
            {"$sort":  {"timestamp": -1}},
            {"$group": {
                "_id":         "$room_id",
                "lastMessage": {"$first": "$$ROOT"},
                "unreadCount": {"$sum": {"$cond": [
                    {"$and": [{"$eq": ["$receiver_id", user_id]}, {"$eq": ["$read", False]}]},
                    1, 0,
                ]}},
            }},
            {"$sort": {"lastMessage.timestamp": -1}},
        ]

        conversations = []
        async for convo in chat_collection.aggregate(pipeline):
            last = convo["lastMessage"]
            other_user_id = last["receiver_id"] if last["sender_id"] == user_id else last["sender_id"]

            other_user = await find_user_by_id_any(other_user_id)
            if other_user:
                other_user["id"]     = str(other_user.get("id", other_user_id))
                other_user.pop("_id", None)
                other_user["online"] = await presence.is_online(other_user_id)
            else:
                other_user = {"id": str(other_user_id), "username": "Unknown", "role": "unknown", "online": False}

            conversations.append({
                "roomId": str(convo["_id"]),
                "lastMessage": {
                    "id":         str(last["_id"]),
                    "senderId":   last.get("sender_id"),
                    "receiverId": last.get("receiver_id"),
                    "message":    last.get("message"),
                    "timestamp":  _iso(last.get("timestamp")),
                    "read":       bool(last.get("read", False)),
                },
                "unreadCount": convo.get("unreadCount", 0),
                "otherUser":   other_user,
            })

        await sio.emit("conversations", {"conversations": conversations}, to=sid)
    except Exception as e:
        await sio.emit("error", {"error": "Failed to retrieve conversations"}, to=sid)


# =============================================================
# Get Users
# =============================================================
@sio.on("get_users")
async def get_users(sid, data=None):
    try:
        session     = await sio.get_session(sid)
        viewer_role = session.get("role")
        if not viewer_role:
            await sio.emit("get_users_response", {"status": "error", "message": "Session missing role"}, to=sid)
            return

        def roles_visible_for(role: str) -> list:
            if role in ("patient", "user"):
                return ["psychiatrist", "counselor"]
            if role in ("psychiatrist", "counselor"):
                return ["user", "patient"]
            return []

        targets = roles_visible_for(viewer_role)
        if not targets:
            await sio.emit("get_users_response", {"status": "error", "message": "Invalid role"}, to=sid)
            return

        results: list = []

        async def load_many(collection_name: str, role_label: str):
            if collection_name not in await db.list_collection_names():
                return
            cursor = db[collection_name].find({}, {"password": 0})
            async for doc in cursor:
                results.append(serialize_user(doc, role_hint=role_label))

        for role in targets:
            if role not in ROLE_COLLECTIONS:
                continue
            coll, _ = ROLE_COLLECTIONS[role]
            await load_many(coll, role)

        await sio.emit("get_users_response", {
            "status": "success",
            "users":  convert_objectid_to_str(results),
        }, to=sid)

    except Exception as e:
        import traceback
        traceback.print_exc()
        await sio.emit("get_users_response", {"status": "error", "message": str(e)}, to=sid)


# =============================================================
# Call Pydantic Models
# =============================================================
class CallInitiatePayload(BaseModel):
    callerId:      str
    callerRole:    Literal["user", "psychiatrist", "counselor"]
    calleeId:      str
    calleeRole:    Literal["user", "psychiatrist", "counselor"]
    callType:      Literal["audio", "video"]
    appointmentId: Optional[str] = None


class CallSessionPayload(BaseModel):
    sessionId: str


class CallEndPayload(BaseModel):
    sessionId:   str
    durationSec: Optional[int] = None


class CallHistoryPayload(BaseModel):
    userId: str
    page:   int = Field(default=1, ge=1)
    limit:  int = Field(default=50, ge=1, le=100)


# =============================================================
# Startup — register billing loop task on FastAPI startup
# =============================================================
def register_socket_startup(fastapi_app):
    # Deprecated: monitor_calls billing loop has been migrated to the Live Sessions Engine.
    pass


# =============================================================
# Wallet helpers — owned by wallet_service.py
# Imported here so internal billing code (monitor_calls, per-message
# charging) can call them without changing call sites.
# =============================================================
from app.database.mongo import wallet_collection, patient_collection, db as mongo_db
from app.services.wallet_service import get_wallet_balance, update_wallet_balance

psychiatrist_call_rates = mongo_db["consultation_rates"]


async def _end_call_by_sessionid(session_id: str, reason: str = "ended"):
    doc = await calls_collection.find_one({"sessionId": session_id})
    if not doc:
        return
    now    = datetime.utcnow()
    start  = doc.get("createdAt")
    duration = int((now - start).total_seconds()) if start else doc.get("durationSec", 0)
    status = "completed" if doc.get("status") == "accepted" else "missed"
    if reason == "insufficient_balance":
        status = "ended_insufficient_balance"

    await calls_collection.update_one(
        {"sessionId": session_id},
        {"$set": {"status": status, "updatedAt": now, "durationSec": duration}},
    )
    payload = {"sessionId": session_id, "status": status, "durationSec": duration, "reason": reason}
    await sio.emit("call_end", payload, room=f"user:{doc['callerId']}")
    await sio.emit("call_end", payload, room=f"user:{doc['calleeId']}")


# Deprecated: monitor_calls loop has been deleted.
# Billing is now exclusively handled by the Phase 5 Live Session Engine.


# =============================================================
# Call Events
# =============================================================
@sio.on("call_initiate")
async def handle_call_initiate(sid, data: Dict[str, Any]):
    try:
        body    = CallInitiatePayload(**(data or {}))
        session = await _get_socket_user(sid)
        if session["userId"] != body.callerId:
            raise ValueError("Forbidden: callerId mismatch")
        await _join_personal_room_if_needed(sid, session["userId"])
        await _ensure_active(body.callerId, body.callerRole)
        await _ensure_active(body.calleeId, body.calleeRole)

        if not await _user_online(body.calleeId):
            raise ValueError(f"{body.calleeRole.capitalize()} is currently offline.")
        if await _user_busy(body.callerId) or await _user_busy(body.calleeId):
            raise ValueError("The person you're trying to call is currently busy.")

        user_id = provider_id = provider_role = None
        if body.callerRole == "user":
            user_id, provider_id, provider_role = body.callerId, body.calleeId, body.calleeRole
        elif body.calleeRole == "user":
            user_id, provider_id, provider_role = body.calleeId, body.callerId, body.callerRole

        wallet_balance    = 0
        paid_seconds      = 0
        paid_minutes      = 0
        per_minute_charge = PER_MINUTE_CHARGE

        if user_id:
            wallet_balance = await get_wallet_balance(user_id)
            if provider_role == "psychiatrist":
                rate_doc = await psychiatrist_call_rates.find_one({"doctorId": provider_id})
                if rate_doc:
                    per_minute_charge = float(rate_doc.get("ratePerMinute", PER_MINUTE_CHARGE))
            if wallet_balance < per_minute_charge:
                raise ValueError("Insufficient balance to start the call. Please recharge.")
            paid_minutes = int(wallet_balance // per_minute_charge)
            paid_seconds = paid_minutes * 60
        else:
            paid_minutes = 9999
            paid_seconds = 9999 * 60

        session_id = uuid.uuid4().hex
        now        = datetime.utcnow()
        record     = {
            "sessionId":        session_id,
            "callerId":         body.callerId,
            "callerRole":       body.callerRole,
            "calleeId":         body.calleeId,
            "calleeRole":       body.calleeRole,
            "callType":         body.callType,
            "status":           "initiated",
            "appointmentId":    body.appointmentId,
            "payingUserId":     user_id,
            "providerId":       provider_id,
            "createdAt":        now,
            "updatedAt":        now,
            "durationSec":      0,
            "paidSecRemaining": paid_seconds,
            "maxPaidMinutes":   paid_minutes,
        }
        await calls_collection.insert_one(record)

        await sio.emit("call_invite", {
            "sessionId":    session_id,
            "fromUserId":   body.callerId,
            "fromRole":     body.callerRole,
            "toUserId":     body.calleeId,
            "toRole":       body.calleeRole,
            "callType":     body.callType,
            "appointmentId": body.appointmentId,
            "createdAt":    _iso(now),
        }, room=f"user:{body.calleeId}")

        await sio.emit("call_initiated", {
            "success":   True,
            "sessionId": session_id,
            "zegoAppId": os.getenv("ZEGO_APP_ID"),
        }, to=sid)

    except ValidationError:
        await _emit_error(sid, "call_initiate", "Invalid call data provided.")
    except Exception as e:
        msg = str(e)
        if "Insufficient balance"  in msg: msg = "💰 Insufficient wallet balance. Please recharge."
        elif "offline"             in msg: msg = "📱 The person is currently offline."
        elif "busy"                in msg: msg = "📞 The person is currently on another call."
        elif "not active"          in msg: msg = "❌ The person is not available."
        elif "Forbidden"           in msg: msg = "🚫 Permission denied."
        await _emit_error(sid, "call_initiate", msg)


@sio.on("call_accept")
async def handle_call_accept(sid, data: Dict[str, Any]):
    try:
        body    = CallSessionPayload(**(data or {}))
        session = await _get_socket_user(sid)
        doc     = await _require_session(body.sessionId, calls_collection)
        if doc.get("status") != "initiated":
            raise ValueError("Call cannot be accepted")
        if session["userId"] not in (doc["callerId"], doc["calleeId"]):
            raise ValueError("Forbidden: not a participant")

        paid_rem = int(doc.get("paidSecRemaining") or 0)
        if paid_rem <= 0:
            wallet_balance = await get_wallet_balance(doc["callerId"])
            if wallet_balance < PER_MINUTE_CHARGE:
                await _emit_error(sid, "call_accept", "Insufficient balance")
                return
            paid_minutes = int(wallet_balance // PER_MINUTE_CHARGE)
            paid_rem     = paid_minutes * 60
            await calls_collection.update_one(
                {"sessionId": body.sessionId},
                {"$set": {"paidSecRemaining": paid_rem, "maxPaidMinutes": paid_minutes}},
            )

        await calls_collection.update_one(
            {"sessionId": body.sessionId},
            {"$set": {"status": "accepted", "updatedAt": datetime.utcnow()}},
        )
        payload = {"sessionId": body.sessionId, "status": "accepted"}
        await sio.emit("call_accept", payload, room=f"user:{doc['callerId']}")
        await sio.emit("call_accept", payload, room=f"user:{doc['calleeId']}")

    except ValidationError as ve:
        await _emit_error(sid, "call_accept", ve.errors())
    except Exception as e:
        await _emit_error(sid, "call_accept", str(e))


@sio.on("call_reject")
async def handle_call_reject(sid, data: Dict[str, Any]):
    try:
        body    = CallSessionPayload(**(data or {}))
        session = await _get_socket_user(sid)
        doc     = await _require_session(body.sessionId, calls_collection)
        if doc.get("status") != "initiated":
            raise ValueError("Call cannot be rejected")
        if session["userId"] not in (doc["callerId"], doc["calleeId"]):
            raise ValueError("Forbidden: not a participant")

        await calls_collection.update_one(
            {"sessionId": body.sessionId},
            {"$set": {"status": "rejected", "updatedAt": datetime.utcnow()}},
        )
        payload = {"sessionId": body.sessionId, "status": "rejected"}
        await sio.emit("call_reject", payload, room=f"user:{doc['callerId']}")
        await sio.emit("call_reject", payload, room=f"user:{doc['calleeId']}")

    except ValidationError as ve:
        await _emit_error(sid, "call_reject", ve.errors())
    except Exception as e:
        await _emit_error(sid, "call_reject", str(e))


@sio.on("call_end")
async def handle_call_end(sid, data: Dict[str, Any]):
    try:
        body    = CallEndPayload(**(data or {}))
        session = await _get_socket_user(sid)
        doc     = await _require_session(body.sessionId, calls_collection)
        if session["userId"] not in (doc["callerId"], doc["calleeId"]):
            raise ValueError("Forbidden: not a participant")

        now      = datetime.utcnow()
        start    = doc.get("createdAt")
        duration = body.durationSec or (int((now - start).total_seconds()) if start else 0)
        status   = "completed" if doc.get("status") == "accepted" else "missed"

        await calls_collection.update_one(
            {"sessionId": body.sessionId},
            {"$set": {"status": status, "updatedAt": now, "durationSec": duration}},
        )
        payload = {"sessionId": body.sessionId, "status": status, "durationSec": duration}
        await sio.emit("call_end", payload, room=f"user:{doc['callerId']}")
        await sio.emit("call_end", payload, room=f"user:{doc['calleeId']}")

    except ValidationError as ve:
        await _emit_error(sid, "call_end", ve.errors())
    except Exception as e:
        await _emit_error(sid, "call_end", str(e))


@sio.on("call_history")
async def handle_call_history(sid, data: Dict[str, Any]):
    try:
        body    = CallHistoryPayload(**(data or {}))
        session = await _get_socket_user(sid)
        if session["userId"] != body.userId:
            raise ValueError("Forbidden: cannot access another user's history")

        skip  = (body.page - 1) * body.limit
        q     = {"$or": [{"callerId": body.userId}, {"calleeId": body.userId}]}
        items = []
        async for d in calls_collection.find(q).sort("createdAt", -1).skip(skip).limit(body.limit):
            items.append(_call_doc_to_public(d))

        total = await calls_collection.count_documents(q)
        await sio.emit("call_history_response", {
            "success":     True,
            "page":        body.page,
            "limit":       body.limit,
            "total":       total,
            "total_pages": (total + body.limit - 1) // body.limit,
            "items":       items,
        }, to=sid)

    except ValidationError as ve:
        await _emit_error(sid, "call_history", ve.errors())
    except Exception as e:
        await _emit_error(sid, "call_history", str(e))


# =============================================================
# Presence / Heartbeat
# =============================================================
@sio.on("check_user_status")
async def handle_check_user_status(sid, data: Dict[str, Any]):
    try:
        user_id = (data or {}).get("userId")
        role    = (data or {}).get("role", "user")
        if not user_id:
            raise ValueError("userId is required")
        await sio.emit("user_status_response", {
            "userId":    user_id,
            "role":      role,
            "isOnline":  await presence.is_online(user_id),
            "timestamp": datetime.utcnow().isoformat(),
        }, to=sid)
    except Exception as e:
        await _emit_error(sid, "check_user_status", str(e))


@sio.on("user_heartbeat")
async def handle_user_heartbeat(sid, data: Dict[str, Any]):
    try:
        user_id = (data or {}).get("userId")
        if user_id:
            # Refresh TTLs so the user isn't evicted from Redis while active
            await presence.refresh_ttl(user_id, sid)
            await sio.emit("heartbeat_ack", {
                "status":    "received",
                "timestamp": datetime.utcnow().isoformat(),
            }, to=sid)
    except Exception:
        pass


@sio.on("call_heartbeat")
async def handle_call_heartbeat(sid, data: Dict[str, Any]):
    try:
        user_id = (data or {}).get("userId")
        call_id = (data or {}).get("callId")
        if user_id and call_id:
            await presence.set_call_heartbeat(call_id, user_id)
            await presence.refresh_ttl(user_id, sid)
            await sio.emit("call_heartbeat_ack", {
                "status": "received"
            }, to=sid)
    except Exception:
        pass
