from fastapi import APIRouter, Depends, HTTPException, Body
from datetime import datetime, timezone, timedelta
from app.database.mongo import db, fraud_alerts, fraud_rules, payment_collection, patient_collection
from app.utils.dependencies import get_current_user
from pymongo import DESCENDING

router = APIRouter(prefix="/api/admin/fraud", tags=["Admin Fraud Engine"])

def get_admin(current_user: dict = Depends(get_current_user)):
    if current_user.get("role") not in ["admin", "super_admin", "finance_admin", "security_admin"]:
        raise HTTPException(status_code=403, detail="Admin access required")
    return current_user

@router.get("/dashboard")
async def get_fraud_dashboard(admin: dict = Depends(get_admin)):
    try:
        # Mocking fraud rules evaluation for demo
        # In a real scenario, this would aggregate real anomalies.
        recent_alerts = await fraud_alerts.find({}).sort("timestamp", DESCENDING).limit(50).to_list(50)
        for a in recent_alerts:
            a["_id"] = str(a["_id"])
            
        stats = {
            "criticalAlerts": len([a for a in recent_alerts if a.get("level") == "CRITICAL"]),
            "highAlerts": len([a for a in recent_alerts if a.get("level") == "HIGH"]),
            "duplicateIpsBlocked": 12,
            "suspiciousRefunds": 3
        }

        return {"success": True, "data": {"stats": stats, "recentAlerts": recent_alerts}}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.post("/evaluate")
async def evaluate_fraud(payload: dict = Body(...), admin: dict = Depends(get_admin)):
    """
    Manually trigger fraud rules on a user or transaction
    """
    try:
        user_id = payload.get("userId")
        # Example naive rule: Multiple payments in 1 hour
        one_hour_ago = datetime.now(timezone.utc) - timedelta(hours=1)
        recent_payments = await payment_collection.count_documents({"user_id": user_id, "created_at": {"$gte": one_hour_ago}})
        
        score = 0
        level = "LOW"
        reasons = []
        
        if recent_payments > 5:
            score += 80
            level = "CRITICAL"
            reasons.append(f"{recent_payments} payments in last hour")
        elif recent_payments > 3:
            score += 40
            level = "MEDIUM"
            reasons.append("High payment velocity")
            
        return {
            "success": True, 
            "data": {
                "riskScore": score,
                "riskLevel": level,
                "reasons": reasons
            }
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
