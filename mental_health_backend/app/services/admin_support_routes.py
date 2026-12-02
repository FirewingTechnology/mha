from fastapi import APIRouter, Depends, HTTPException, Body
from datetime import datetime, timezone
from typing import Dict, Any, List
from bson import ObjectId
from app.database.mongo import db, support_tickets, ticket_replies
from app.utils.dependencies import get_current_user
from pymongo import DESCENDING

router = APIRouter(prefix="/api/admin/support", tags=["Admin Support CRM"])

def get_admin(current_user: dict = Depends(get_current_user)):
    if current_user.get("role") not in ["admin", "super_admin", "support_admin"]:
        raise HTTPException(status_code=403, detail="Support Admin access required")
    return current_user

# ---------------------------------------------------------
# TICKET MANAGEMENT
# ---------------------------------------------------------
@router.get("/tickets")
async def get_tickets(admin: dict = Depends(get_admin), status: str = None, priority: str = None):
    try:
        query = {}
        if status:
            query["status"] = status
        if priority:
            query["priority"] = priority
            
        tickets = await support_tickets.find(query).sort("createdAt", DESCENDING).to_list(length=100)
        
        # Convert ObjectIds to strings
        for t in tickets:
            t["_id"] = str(t["_id"])
            
        return {"success": True, "data": tickets}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.post("/ticket")
async def create_ticket(
    payload: dict = Body(...),
    admin: dict = Depends(get_admin)
):
    try:
        now = datetime.now(timezone.utc)
        doc = {
            "userId": payload.get("userId"),
            "subject": payload.get("subject"),
            "description": payload.get("description"),
            "status": "OPEN",
            "priority": payload.get("priority", "MEDIUM"),
            "category": payload.get("category", "General"),
            "createdAt": now,
            "updatedAt": now,
            "assignedTo": None
        }
        res = await support_tickets.insert_one(doc)
        return {"success": True, "ticketId": str(res.inserted_id)}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.patch("/ticket/{ticket_id}/status")
async def update_ticket_status(ticket_id: str, payload: dict = Body(...), admin: dict = Depends(get_admin)):
    try:
        new_status = payload.get("status")
        now = datetime.now(timezone.utc)
        res = await support_tickets.update_one(
            {"_id": ObjectId(ticket_id)},
            {"$set": {"status": new_status, "updatedAt": now}}
        )
        if res.matched_count == 0:
            raise HTTPException(status_code=404, detail="Ticket not found")
        return {"success": True, "message": f"Status updated to {new_status}"}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.post("/ticket/{ticket_id}/reply")
async def add_reply(ticket_id: str, payload: dict = Body(...), admin: dict = Depends(get_admin)):
    try:
        now = datetime.now(timezone.utc)
        doc = {
            "ticketId": str(ticket_id),
            "adminId": admin.get("userId"),
            "message": payload.get("message"),
            "isInternalNote": payload.get("isInternalNote", False),
            "createdAt": now
        }
        await ticket_replies.insert_one(doc)
        
        # Auto-update status to IN_PROGRESS if an admin replies
        if not doc["isInternalNote"]:
            await support_tickets.update_one(
                {"_id": ObjectId(ticket_id)},
                {"$set": {"status": "WAITING_FOR_USER", "updatedAt": now}}
            )
            
        return {"success": True}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/ticket/{ticket_id}/replies")
async def get_replies(ticket_id: str, admin: dict = Depends(get_admin)):
    try:
        replies = await ticket_replies.find({"ticketId": str(ticket_id)}).sort("createdAt", 1).to_list(length=100)
        for r in replies:
            r["_id"] = str(r["_id"])
        return {"success": True, "data": replies}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
