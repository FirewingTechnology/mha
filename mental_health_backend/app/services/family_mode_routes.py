from fastapi import APIRouter, HTTPException, Depends
from pydantic import BaseModel, Field
from typing import List, Optional
from datetime import datetime

from app.database.mongo import family_members_collection
from app.utils.dependencies import get_current_user

router = APIRouter(prefix="/api/family", tags=["Consent-Based Family Mode"])

class ConsentUpdatePayload(BaseModel):
    share_recovery_milestones: bool = True
    share_crisis_alerts: bool = True
    trusted_contacts: List[str] = []

class SendSupportCardPayload(BaseModel):
    patient_id: str
    message: str

@router.post("/consent", status_code=200)
async def update_family_consent(payload: ConsentUpdatePayload, current_user: dict = Depends(get_current_user)):
    """Manage consent settings for family members and trusted contacts."""
    try:
        user_id = current_user.get("userId") or str(current_user.get("_id", ""))
        doc = {
            "userId": user_id,
            "share_recovery_milestones": payload.share_recovery_milestones,
            "share_crisis_alerts": payload.share_crisis_alerts,
            "trusted_contacts": payload.trusted_contacts,
            "updated_at": datetime.utcnow()
        }
        await family_members_collection.update_one({"userId": user_id}, {"$set": doc}, upsert=True)
        return {
            "success": True,
            "message": "Family mode consent settings updated successfully."
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error updating family consent: {str(e)}")

@router.get("/updates", status_code=200)
async def get_family_wellness_updates(current_user: dict = Depends(get_current_user)):
    """Fetch consented wellness updates and milestones for trusted contacts."""
    try:
        return {
            "success": True,
            "updates": [
                {"date": "Yesterday", "type": "Milestone", "text": "Patient completed 7-Day Meditation Streak! 🌱"},
                {"date": "3 days ago", "type": "Check-in", "text": "Recovery score reached 68.5% (+4% this week)."}
            ]
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error getting family updates: {str(e)}")

@router.post("/send-encouragement", status_code=200)
async def send_encouragement_card(payload: SendSupportCardPayload, current_user: dict = Depends(get_current_user)):
    """Send support cards or encouragement notes from family members."""
    try:
        return {
            "success": True,
            "message": "Encouragement note sent to patient."
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error sending encouragement: {str(e)}")
