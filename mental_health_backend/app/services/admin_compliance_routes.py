from fastapi import APIRouter, Depends, HTTPException, Request
from datetime import datetime, timezone
from typing import Dict, Any, List
from app.database.mongo import db, audit_events, security_events
from app.utils.dependencies import get_current_user
from pymongo import DESCENDING

router = APIRouter(prefix="/api/admin/compliance", tags=["Admin Compliance Center"])

def get_admin(current_user: dict = Depends(get_current_user)):
    if current_user.get("role") not in ["admin", "super_admin", "compliance_admin"]:
        raise HTTPException(status_code=403, detail="Compliance Admin access required")
    return current_user

@router.get("/audit-logs")
async def get_audit_logs(admin: dict = Depends(get_admin), limit: int = 100):
    try:
        logs = await audit_events.find({}).sort("timestamp", DESCENDING).limit(limit).to_list(length=limit)
        for log in logs:
            log["_id"] = str(log["_id"])
        return {"success": True, "data": logs}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/security-events")
async def get_security_events(admin: dict = Depends(get_admin), limit: int = 100):
    try:
        events = await security_events.find({}).sort("timestamp", DESCENDING).limit(limit).to_list(length=limit)
        for ev in events:
            ev["_id"] = str(ev["_id"])
        return {"success": True, "data": events}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.post("/log-event")
async def log_compliance_event(action: str, resource_id: str, admin: dict = Depends(get_admin), request: Request = None):
    try:
        ip = request.client.host if request else "unknown"
        doc = {
            "timestamp": datetime.now(timezone.utc),
            "adminId": admin.get("userId"),
            "action": action,
            "resourceId": resource_id,
            "ipAddress": ip
        }
        await audit_events.insert_one(doc)
        return {"success": True}
    except Exception as e:
        # Silently fail for logging to not interrupt critical path
        return {"success": False, "error": str(e)}
