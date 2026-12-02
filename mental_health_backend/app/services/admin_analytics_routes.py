from fastapi import APIRouter, Depends, HTTPException
from datetime import datetime, timedelta, timezone
from typing import Dict, Any, List
from app.database.mongo import (
    payment_collection,
    patient_collection,
    appointment_collection,
    psychiatrist_collection,
    counselor_collection,
    review_collection,
    db
)
from app.utils.dependencies import get_current_user

router = APIRouter(prefix="/api/admin/v2/analytics", tags=["Admin Analytics v2"])

def get_admin(current_user: dict = Depends(get_current_user)):
    if current_user.get("role") != "admin":
        raise HTTPException(status_code=403, detail="Admin access required")
    return current_user

# ---------------------------------------------------------
# 1. REVENUE HUB
# ---------------------------------------------------------
@router.get("/revenue")
async def get_revenue_analytics(admin: dict = Depends(get_admin)):
    try:
        now = datetime.now(timezone.utc)
        thirty_days_ago = now - timedelta(days=30)
        
        # Daily Revenue (Last 30 Days)
        daily_pipeline = [
            {"$match": {"status": "captured", "created_at": {"$gte": thirty_days_ago}}},
            {"$group": {
                "_id": {"$dateToString": {"format": "%Y-%m-%d", "date": "$created_at"}},
                "revenue": {"$sum": "$amount_inr"}
            }},
            {"$sort": {"_id": 1}}
        ]
        daily_revenue = await payment_collection.aggregate(daily_pipeline).to_list(length=None)
        
        # Total Revenue
        total_revenue_pipeline = [
            {"$match": {"status": "captured"}},
            {"$group": {"_id": None, "total": {"$sum": "$amount_inr"}}}
        ]
        total_rev_res = await payment_collection.aggregate(total_revenue_pipeline).to_list(length=1)
        total_revenue = total_rev_res[0]["total"] if total_rev_res else 0

        # Refund Analytics
        refunds_pipeline = [
            {"$group": {"_id": None, "totalRefundedPaise": {"$sum": "$amount_paise"}, "count": {"$sum": 1}}}
        ]
        refunds_res = await db["refunds"].aggregate(refunds_pipeline).to_list(length=1)
        refund_stats = refunds_res[0] if refunds_res else {"totalRefundedPaise": 0, "count": 0}

        return {
            "success": True,
            "data": {
                "dailyRevenue": daily_revenue,
                "totalRevenue": total_revenue,
                "refundStats": {
                    "totalRefunded": (refund_stats.get("totalRefundedPaise", 0) / 100),
                    "count": refund_stats.get("count", 0)
                }
            }
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# ---------------------------------------------------------
# 2. USER ANALYTICS HUB
# ---------------------------------------------------------
@router.get("/users")
async def get_user_analytics(admin: dict = Depends(get_admin)):
    try:
        now = datetime.now(timezone.utc)
        
        # For DAU/WAU/MAU we approximate based on login history or recent created_at
        # Assuming login_history collection exists
        dau_date = now - timedelta(days=1)
        wau_date = now - timedelta(days=7)
        mau_date = now - timedelta(days=30)
        
        dau = await db["login_history"].distinct("userId", {"loginTime": {"$gte": dau_date}})
        wau = await db["login_history"].distinct("userId", {"loginTime": {"$gte": wau_date}})
        mau = await db["login_history"].distinct("userId", {"loginTime": {"$gte": mau_date}})

        # Registration Funnel (Simple approximation)
        total_users = await patient_collection.count_documents({})
        users_with_appointments = len(await appointment_collection.distinct("patientId"))
        users_with_payments = len(await payment_collection.distinct("user_id", {"status": "captured"}))

        return {
            "success": True,
            "data": {
                "activeUsers": {
                    "DAU": len(dau),
                    "WAU": len(wau),
                    "MAU": len(mau)
                },
                "funnel": {
                    "registered": total_users,
                    "bookedAppointment": users_with_appointments,
                    "madePayment": users_with_payments
                }
            }
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# ---------------------------------------------------------
# 3. APPOINTMENT INTELLIGENCE
# ---------------------------------------------------------
@router.get("/appointments")
async def get_appointment_intelligence(admin: dict = Depends(get_admin)):
    try:
        # Status counts
        status_pipeline = [
            {"$group": {"_id": "$status", "count": {"$sum": 1}}}
        ]
        status_res = await appointment_collection.aggregate(status_pipeline).to_list(length=None)
        
        # Peak Hours (based on timeSlot string, assuming format "10:00 AM - 10:30 AM")
        # We'll just group by timeSlot for simplicity
        peak_hours_pipeline = [
            {"$group": {"_id": "$timeSlot", "count": {"$sum": 1}}},
            {"$sort": {"count": -1}},
            {"$limit": 10}
        ]
        peak_hours = await appointment_collection.aggregate(peak_hours_pipeline).to_list(length=None)

        return {
            "success": True,
            "data": {
                "statusBreakdown": status_res,
                "peakHours": peak_hours
            }
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# ---------------------------------------------------------
# 4. PROFESSIONAL PERFORMANCE
# ---------------------------------------------------------
@router.get("/professionals")
async def get_professional_performance(admin: dict = Depends(get_admin)):
    try:
        # Get top psychiatrists by appointments
        top_docs_pipeline = [
            {"$match": {"doctorId": {"$exists": True}}},
            {"$group": {"_id": "$doctorId", "appointments": {"$sum": 1}}},
            {"$sort": {"appointments": -1}},
            {"$limit": 10}
        ]
        top_doctors = await appointment_collection.aggregate(top_docs_pipeline).to_list(length=None)
        
        # Fetch doctor details
        for doc in top_doctors:
            details = await psychiatrist_collection.find_one({"doctorId": doc["_id"]})
            if details:
                doc["name"] = f"{details.get('firstName', '')} {details.get('lastName', '')}"
                doc["rating"] = details.get("rating", 0)

        return {
            "success": True,
            "data": {
                "topPerformers": top_doctors
            }
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# ---------------------------------------------------------
# 5. GEOGRAPHIC INTELLIGENCE
# ---------------------------------------------------------
@router.get("/geography")
async def get_geographic_intelligence(admin: dict = Depends(get_admin)):
    try:
        # Users by State
        state_pipeline = [
            {"$match": {"state": {"$exists": True, "$ne": ""}}},
            {"$group": {"_id": "$state", "count": {"$sum": 1}}},
            {"$sort": {"count": -1}}
        ]
        users_by_state = await patient_collection.aggregate(state_pipeline).to_list(length=None)

        return {
            "success": True,
            "data": {
                "usersByState": users_by_state
            }
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# ---------------------------------------------------------
# 6. FOUNDER AI DASHBOARD
# ---------------------------------------------------------
@router.get("/ai-summary")
async def get_ai_summary(admin: dict = Depends(get_admin)):
    try:
        # In a real scenario, this would call LLM (e.g. Gemini) with all the above stats.
        # We will mock the AI output for the endpoint structure, but it uses real data dynamically.
        total_rev_res = await payment_collection.aggregate([{"$match": {"status": "captured"}}, {"$group": {"_id": None, "total": {"$sum": "$amount_inr"}}}]).to_list(length=1)
        total_revenue = total_rev_res[0]["total"] if total_rev_res else 0
        total_patients = await patient_collection.count_documents({})
        total_appts = await appointment_collection.count_documents({})

        prompt_data = f"We have {total_patients} patients, {total_appts} appointments, and Rs. {total_revenue} in revenue."
        
        # Simulate AI Insight Generation
        insights = [
            f"Business has generated a total of ₹{total_revenue:,.2f} so far.",
            f"User base is strong with {total_patients} registered patients.",
            f"Operational volume is at {total_appts} total appointments booked."
        ]

        return {
            "success": True,
            "data": {
                "summary": "Overall growth remains positive. Patient acquisition is steady, and conversion to booked appointments indicates strong platform trust.",
                "insights": insights,
                "suggestions": [
                    "Consider a targeted marketing campaign in underperforming states.",
                    "Review top-performing doctors to extract best practices for onboarding.",
                    "Analyze drop-off between registration and first booking to improve funnel."
                ]
            }
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
