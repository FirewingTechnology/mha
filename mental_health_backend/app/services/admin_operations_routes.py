from fastapi import APIRouter, Depends, HTTPException, Request
from datetime import datetime, timedelta, timezone
from typing import Dict, Any, List
from app.database.mongo import (
    db,
    payment_collection,
    patient_collection,
    appointment_collection,
    psychiatrist_collection,
    counselor_collection,
    review_collection,
    finance_audit_logs,
    system_alerts
)
from app.utils.dependencies import get_current_user
from app.utils.cache import analytics_cache
from pymongo import DESCENDING

router = APIRouter(prefix="/api/admin/operations", tags=["Admin Operations v2"])

def get_admin(current_user: dict = Depends(get_current_user)):
    if current_user.get("role") != "admin":
        raise HTTPException(status_code=403, detail="Admin access required")
    return current_user

# ---------------------------------------------------------
# SECTION 1 - PATIENT 360
# ---------------------------------------------------------
@router.get("/patient-360/{patient_id}")
async def get_patient_360(patient_id: str, admin: dict = Depends(get_admin)):
    try:
        # Profile
        profile = await patient_collection.find_one({"userId": patient_id}, {"_id": 0})
        if not profile:
            # Maybe they are a general user without patient record
            profile = await db["users"].find_one({"userId": patient_id}, {"_id": 0, "password": 0})
        
        # Wallet
        wallet = await db["wallet"].find_one({"userId": patient_id}, {"_id": 0})
        
        # Payments
        payments = await payment_collection.find({"user_id": patient_id}, {"_id": 0}).sort("created_at", DESCENDING).to_list(length=50)
        
        # Appointments
        appointments = await appointment_collection.find({"patientId": patient_id}, {"_id": 0}).sort("createdAt", DESCENDING).to_list(length=50)
        
        # Reviews
        reviews = await review_collection.find({"patientId": patient_id}, {"_id": 0}).to_list(length=50)

        # Call History
        calls = await db["video_call_history"].find({"userId": patient_id}, {"_id": 0}).to_list(length=50)
        
        # Chat Rooms
        rooms = await db["rooms"].find({"participants": patient_id}, {"_id": 0}).to_list(length=20)
        
        return {
            "success": True,
            "data": {
                "profile": profile,
                "wallet": wallet,
                "payments": payments,
                "appointments": appointments,
                "reviews": reviews,
                "calls": calls,
                "rooms": rooms
            }
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# ---------------------------------------------------------
# SECTION 2 - PROFESSIONAL 360
# ---------------------------------------------------------
@router.get("/professional-360/{professional_id}")
async def get_professional_360(professional_id: str, admin: dict = Depends(get_admin)):
    try:
        profile = await psychiatrist_collection.find_one({"doctorId": professional_id}, {"_id": 0})
        if not profile:
            profile = await counselor_collection.find_one({"counselorId": professional_id}, {"_id": 0})
            
        if not profile:
            raise HTTPException(status_code=404, detail="Professional not found")

        appointments = await appointment_collection.find({
            "$or": [{"doctorId": professional_id}, {"counselorId": professional_id}]
        }, {"_id": 0}).sort("createdAt", DESCENDING).to_list(length=100)

        completed = [a for a in appointments if a.get("status") == "COMPLETED"]
        cancelled = [a for a in appointments if a.get("status") == "CANCELLED"]
        
        total_revenue = sum(float(a.get("consultationFee") or 0) for a in completed)

        return {
            "success": True,
            "data": {
                "profile": profile,
                "metrics": {
                    "totalAppointments": len(appointments),
                    "completed": len(completed),
                    "cancelled": len(cancelled),
                    "revenueGenerated": total_revenue,
                    "completionRate": (len(completed) / len(appointments) * 100) if appointments else 0
                },
                "appointments": appointments[:50]
            }
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# ---------------------------------------------------------
# SECTION 3 - FINANCE EXPLORER
# ---------------------------------------------------------
@router.get("/finance-overview")
@analytics_cache(ttl_seconds=300) # Cache for 5 mins
async def get_finance_overview(request: Request, admin: dict = Depends(get_admin)):
    try:
        now = datetime.now(timezone.utc)
        today = now.replace(hour=0, minute=0, second=0, microsecond=0)
        week_start = today - timedelta(days=today.weekday())
        month_start = today.replace(day=1)
        year_start = today.replace(month=1, day=1)

        def make_pipeline(start_date):
            return [
                {"$match": {"status": "captured", "created_at": {"$gte": start_date}}},
                {"$group": {"_id": None, "total": {"$sum": "$amount_inr"}}}
            ]

        async def get_total(date):
            res = await payment_collection.aggregate(make_pipeline(date)).to_list(1)
            return res[0]["total"] if res else 0

        today_rev = await get_total(today)
        week_rev = await get_total(week_start)
        month_rev = await get_total(month_start)
        year_rev = await get_total(year_start)

        refunds_res = await db["refunds"].aggregate([
            {"$group": {"_id": None, "totalPaise": {"$sum": "$amount_paise"}}}
        ]).to_list(1)
        refund_amount = (refunds_res[0]["totalPaise"] / 100) if refunds_res else 0

        wallet_res = await db["wallet"].aggregate([
            {"$group": {"_id": None, "liability": {"$sum": "$balance"}}}
        ]).to_list(1)
        wallet_liability = wallet_res[0]["liability"] if wallet_res else 0

        return {
            "success": True,
            "data": {
                "todayRevenue": today_rev,
                "weeklyRevenue": week_rev,
                "monthlyRevenue": month_rev,
                "yearlyRevenue": year_rev,
                "refundAmount": refund_amount,
                "walletLiability": wallet_liability
            }
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# ---------------------------------------------------------
# SECTION 4 - FINANCE AUDIT CENTER
# ---------------------------------------------------------
@router.get("/finance-audit")
async def get_finance_audit(admin: dict = Depends(get_admin), limit: int = 100):
    try:
        logs = await finance_audit_logs.find({}, {"_id": 0}).sort("timestamp", DESCENDING).limit(limit).to_list(length=limit)
        return {"success": True, "data": logs}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# ---------------------------------------------------------
# SECTION 8 - SYSTEM ALERT CENTER
# ---------------------------------------------------------
@router.get("/system-alerts")
async def get_system_alerts(admin: dict = Depends(get_admin), limit: int = 50):
    try:
        alerts = await system_alerts.find({}, {"_id": 0}).sort("timestamp", DESCENDING).limit(limit).to_list(length=limit)
        return {"success": True, "data": alerts}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# ---------------------------------------------------------
# SECTION 10 - OPERATIONAL INTELLIGENCE
# ---------------------------------------------------------
@router.get("/operational-intelligence")
@analytics_cache(ttl_seconds=3600) # Cache for 1 hour
async def get_operational_intelligence(request: Request, admin: dict = Depends(get_admin)):
    try:
        # High churn logic: users registered > 30 days ago, with 0 appointments
        thirty_days_ago = datetime.now(timezone.utc) - timedelta(days=30)
        
        inactive_pipeline = [
            {"$lookup": {
                "from": "appointments",
                "localField": "userId",
                "foreignField": "patientId",
                "as": "user_appointments"
            }},
            {"$match": {
                "user_appointments": {"$size": 0}
            }},
            {"$limit": 100}
        ]
        high_churn_users = await patient_collection.aggregate(inactive_pipeline).to_list(length=None)
        
        # Clean up _id for JSON serialization
        for u in high_churn_users:
            u.pop("_id", None)
            u.pop("user_appointments", None)

        return {
            "success": True,
            "data": {
                "inactiveUsersCount": len(high_churn_users),
                "highChurnUsers": high_churn_users,
                "recommendedActions": [
                    "Send re-engagement email campaign to inactive users.",
                    "Offer first-time consultation discount."
                ]
            }
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
