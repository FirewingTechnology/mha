from fastapi import APIRouter, Depends, HTTPException, Body
from datetime import datetime, timezone
from typing import Dict, Any, List
from bson import ObjectId
from app.database.mongo import db, broadcast_campaigns
from app.utils.dependencies import get_current_user
from pymongo import DESCENDING

router = APIRouter(prefix="/api/admin/broadcast", tags=["Admin Broadcast Center"])

def get_admin(current_user: dict = Depends(get_current_user)):
    if current_user.get("role") not in ["admin", "super_admin", "operations_admin"]:
        raise HTTPException(status_code=403, detail="Operations Admin access required")
    return current_user

@router.get("/campaigns")
async def get_campaigns(admin: dict = Depends(get_admin)):
    try:
        campaigns = await broadcast_campaigns.find({}).sort("createdAt", DESCENDING).to_list(length=100)
        for c in campaigns:
            c["_id"] = str(c["_id"])
        return {"success": True, "data": campaigns}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.post("/send")
async def send_broadcast(payload: dict = Body(...), admin: dict = Depends(get_admin)):
    try:
        now = datetime.now(timezone.utc)
        doc = {
            "title": payload.get("title"),
            "message": payload.get("message"),
            "target": payload.get("target"), # e.g. "All Users", "Inactive Users"
            "type": payload.get("type", "EMAIL"), # EMAIL, SMS, PUSH
            "status": "DELIVERED", # For simplicity, auto-deliver
            "metrics": {
                "delivered": 1500, # Mock metrics for tracking demo
                "opened": 450,
                "clicked": 120
            },
            "createdAt": now,
            "senderId": admin.get("userId")
        }
        res = await broadcast_campaigns.insert_one(doc)
        
        # Here we would normally trigger FCM, AWS SES, or Twilio
        
        return {"success": True, "campaignId": str(res.inserted_id)}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
