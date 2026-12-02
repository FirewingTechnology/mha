from fastapi import APIRouter, Depends, HTTPException, Query
from typing import List, Dict, Any, Optional
from app.database.mongo import db, chat_collection
from app.utils.dependencies import get_current_user
from app.services.chat_routes import find_user_by_id_any, presence, _iso, serialize_canonical_message

router = APIRouter(prefix="/api/chat", tags=["Chat"])

@router.get("/rooms")
async def get_chat_rooms(current_user: dict = Depends(get_current_user)):
    user_id = str(current_user.get("_id") or current_user.get("userId") or current_user.get("patientId") or current_user.get("psychiatristId") or current_user.get("counselorId"))
    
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

    rooms_data = []
    async for convo in chat_collection.aggregate(pipeline):
        last = convo["lastMessage"]
        other_user_id = last["receiver_id"] if last["sender_id"] == user_id else last["sender_id"]

        other_user = await find_user_by_id_any(other_user_id)
        is_online = await presence.is_online(other_user_id)
        
        name = "Unknown"
        role = "Professional"
        specialty = "General"
        
        if other_user:
            name = other_user.get("fullName") or other_user.get("username") or "Unknown"
            role_raw = other_user.get("role", "Professional").lower()
            if role_raw in ["psychiatrist", "doctor"]:
                role = "Psychiatrist"
                specialty = other_user.get("specialty", "Psychiatry")
            elif role_raw == "counselor":
                role = "Counsellor"
                specialty = other_user.get("specialty", "Counseling")
            elif role_raw == "patient" or role_raw == "user":
                role = "Buddy"
                specialty = ""

        # Format time for flutter
        last_time = ""
        if last.get("timestamp"):
            dt = last["timestamp"]
            last_time = f"{dt.hour}:{str(dt.minute).zfill(2)}"

        rooms_data.append({
            "roomId": str(convo["_id"]),
            "role": role,
            "name": name,
            "specialty": specialty,
            "lastMessage": last.get("message", ""),
            "lastTime": last_time,
            "unread": convo.get("unreadCount", 0),
            "isOnline": is_online,
            "otherUserId": other_user_id
        })

    return {"status": "success", "data": rooms_data}


@router.get("/history")
@router.get("/messages")
async def get_chat_history_rest(
    sessionId: Optional[str] = Query(None),
    roomId: Optional[str] = Query(None),
    page: int = Query(1, ge=1),
    limit: int = Query(100, ge=1, le=200),
    current_user: dict = Depends(get_current_user)
):
    target_id = sessionId or roomId
    if not target_id:
        raise HTTPException(status_code=400, detail="Missing sessionId or roomId")
        
    clean_sid = str(target_id).replace("consultation:", "")
    query = {"$or": [
        {"session_id": clean_sid},
        {"session_id": str(target_id)},
        {"room_id": clean_sid},
        {"room_id": str(target_id)},
    ]}
    
    skip = (page - 1) * limit
    cursor = chat_collection.find(query).sort("timestamp", 1).skip(skip).limit(limit)
    total = await chat_collection.count_documents(query)
    
    messages = []
    async for msg in cursor:
        messages.append(serialize_canonical_message(msg))
        
    return {
        "status": "success",
        "sessionId": clean_sid,
        "roomId": clean_sid,
        "messages": messages,
        "total": total,
        "page": page,
        "limit": limit
    }
