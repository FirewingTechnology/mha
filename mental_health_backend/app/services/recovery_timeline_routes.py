from fastapi import APIRouter, HTTPException, Depends
from pydantic import BaseModel
from typing import List, Optional
from datetime import datetime

from app.database.mongo import recovery_timelines_collection
from app.utils.dependencies import get_current_user

router = APIRouter(prefix="/api/recovery", tags=["Recovery Engine"])

class CheckinPayload(BaseModel):
    mood: Optional[str] = "Calm"
    sleep_hours: Optional[float] = 7.0
    meditation_mins: Optional[int] = 10
    exercise_mins: Optional[int] = 15
    journal_written: Optional[bool] = True

@router.get("/journey", status_code=200)
async def get_recovery_journey(current_user: dict = Depends(get_current_user)):
    """Fetch user's animated recovery roadmap (Day 1..365) and recovery %."""
    try:
        user_id = current_user.get("userId") or str(current_user.get("_id", ""))
        
        milestones = [
            {"day": 1, "title": "First Step to Peace", "completed": True, "badge": "🌱 Hope Badge"},
            {"day": 5, "title": "Emotional Release", "completed": True, "badge": "🧘 Calm Badge"},
            {"day": 12, "title": "Inner Resilience", "completed": True, "badge": "🛡️ Resilience Badge"},
            {"day": 30, "title": "Mind Master", "completed": False, "badge": "🌟 Growth Badge"},
            {"day": 90, "title": "Sustained Healing", "completed": False, "badge": "👑 Mastery Badge"},
            {"day": 365, "title": "Total Transformation", "completed": False, "badge": "🏆 Phoenix Badge"},
        ]

        return {
            "success": True,
            "user_id": user_id,
            "current_day": 14,
            "recovery_percentage": 68.5,
            "streaks": {
                "meditation_streak": 5,
                "sleep_streak": 3,
                "journal_streak": 7
            },
            "milestones": milestones
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error getting recovery journey: {str(e)}")

@router.post("/checkin", status_code=201)
async def log_recovery_checkin(payload: CheckinPayload, current_user: dict = Depends(get_current_user)):
    """Log daily recovery parameters to boost recovery % score."""
    try:
        user_id = current_user.get("userId") or str(current_user.get("_id", ""))
        doc = {
            "userId": user_id,
            "mood": payload.mood,
            "sleep_hours": payload.sleep_hours,
            "meditation_mins": payload.meditation_mins,
            "exercise_mins": payload.exercise_mins,
            "journal_written": payload.journal_written,
            "timestamp": datetime.utcnow()
        }
        await recovery_timelines_collection.insert_one(doc)

        return {
            "success": True,
            "message": "Daily recovery check-in recorded successfully",
            "earned_xp": 50
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error saving recovery checkin: {str(e)}")
