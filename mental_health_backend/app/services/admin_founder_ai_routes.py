from fastapi import APIRouter, Depends, HTTPException, Request
from datetime import datetime, timezone, timedelta
import os
import json
from app.database.mongo import db, payment_collection, patient_collection, appointment_collection
from app.utils.dependencies import get_current_user
from app.utils.cache import analytics_cache
from openai import OpenAI

router = APIRouter(prefix="/api/admin/ai", tags=["Real AI Founder Insights"])

def get_admin(current_user: dict = Depends(get_current_user)):
    if current_user.get("role") not in ["admin", "super_admin"]:
        raise HTTPException(status_code=403, detail="Super Admin access required for AI Insights")
    return current_user

def get_openai_client():
    api_key = os.getenv("OPENAI_API_KEY")
    if not api_key:
        return None
    return OpenAI(api_key=api_key)

# ---------------------------------------------------------
# 1. FOUNDER COMMAND CENTER (AI SUMMARY & BUSINESS HEALTH)
# ---------------------------------------------------------
@router.get("/business-health")
@analytics_cache(ttl_seconds=3600) # Cache for 1 hour to save LLM costs
async def get_business_health(request: Request, admin: dict = Depends(get_admin)):
    try:
        # 1. Gather Real Production Data
        total_rev_res = await payment_collection.aggregate([
            {"$match": {"status": "captured"}}, 
            {"$group": {"_id": None, "total": {"$sum": "$amount_inr"}}}
        ]).to_list(1)
        total_revenue = total_rev_res[0]["total"] if total_rev_res else 0
        
        total_patients = await patient_collection.count_documents({})
        total_appts = await appointment_collection.count_documents({})
        
        client = get_openai_client()
        
        if not client:
            # Fallback if OPENAI_API_KEY is not configured
            return {
                "success": True,
                "data": {
                    "healthScore": 85,
                    "revenueScore": 80,
                    "growthScore": 90,
                    "retentionScore": 75,
                    "operationsScore": 88,
                    "supportScore": 92,
                    "summary": "OPENAI_API_KEY is missing. Add it to .env to see real insights.",
                    "insights": ["Platform revenue is steady.", "Patient acquisition looks good."],
                    "revenueForecast30Days": total_revenue * 1.1 
                }
            }

        # 2. Build the prompt for the LLM
        prompt = f"""
        You are an expert SaaS Healthcare Founder Intelligence AI.
        Analyze the following real-time data from our platform:
        - Total Revenue: ₹{total_revenue}
        - Total Registered Patients: {total_patients}
        - Total Appointments Booked: {total_appts}
        
        Provide a JSON response with:
        1. "healthScore": Overall business health (0-100)
        2. "revenueScore": Revenue performance score (0-100)
        3. "growthScore": Acquisition growth score (0-100)
        4. "retentionScore": User retention score (0-100)
        5. "operationsScore": Operational efficiency score (0-100)
        6. "supportScore": Customer support & satisfaction score (0-100)
        7. "summary": A 2-sentence executive summary.
        8. "insights": An array of 3 actionable insights or risks.
        9. "revenueForecast30Days": A numeric prediction of revenue for the next 30 days.
        
        JSON ONLY. No markdown blocks.
        """

        # 3. Call OpenAI
        response = client.chat.completions.create(
            model="gpt-4o-mini",
            messages=[
                {"role": "system", "content": "You are a financial and operational AI analyst."},
                {"role": "user", "content": prompt}
            ],
            temperature=0.3,
            response_format={"type": "json_object"}
        )

        result_text = response.choices[0].message.content
        ai_data = json.loads(result_text)

        return {
            "success": True,
            "data": ai_data
        }

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# ---------------------------------------------------------
# 2. CHURN ANALYSIS & RECOVERY
# ---------------------------------------------------------
@router.get("/churn-analysis")
async def get_churn_analysis(admin: dict = Depends(get_admin)):
    try:
        thirty_days_ago = datetime.now(timezone.utc) - timedelta(days=30)
        
        # Get users with 0 appointments
        inactive_pipeline = [
            {"$lookup": {
                "from": "appointments",
                "localField": "userId",
                "foreignField": "patientId",
                "as": "user_appointments"
            }},
            {"$match": {"user_appointments": {"$size": 0}}},
            {"$limit": 50}
        ]
        high_churn_users = await patient_collection.aggregate(inactive_pipeline).to_list(length=None)
        
        client = get_openai_client()
        if not client:
            return {"success": True, "data": {"strategy": "API key missing. Run email campaigns."}}

        prompt = f"""
        We have {len(high_churn_users)} users who registered over a month ago but never booked an appointment.
        Provide a structured JSON response with:
        1. "churnReason": A short hypothesis on why they dropped off.
        2. "strategy": A 2-sentence recovery strategy.
        3. "emailTemplate": A short subject line and 2-line body for an email to win them back.
        JSON ONLY.
        """

        response = client.chat.completions.create(
            model="gpt-4o-mini",
            messages=[{"role": "user", "content": prompt}],
            temperature=0.4,
            response_format={"type": "json_object"}
        )

        return {
            "success": True,
            "data": json.loads(response.choices[0].message.content)
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
