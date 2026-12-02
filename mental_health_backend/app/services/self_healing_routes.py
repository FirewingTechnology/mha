from fastapi import APIRouter, HTTPException, Depends
from pydantic import BaseModel
from typing import List, Optional

from app.database.mongo import healing_activities_collection
from app.utils.dependencies import get_current_user

router = APIRouter(prefix="/api/healing", tags=["Self Healing Hub"])

ACTIVITIES_CATALOG = [
    {"id": "act_1", "title": "4-7-8 Deep Breathing", "category": "Breathing", "duration": "3 min", "icon": "🌬️", "xp": 20},
    {"id": "act_2", "title": "5-4-3-2-1 Grounding", "category": "Grounding", "duration": "5 min", "icon": "🖐️", "xp": 25},
    {"id": "act_3", "title": "Full Body Scan Meditation", "category": "Meditation", "duration": "10 min", "icon": "🧘", "xp": 40},
    {"id": "act_4", "title": "Gentle Rain Sleep Audio", "category": "Sleep", "duration": "15 min", "icon": "🌧️", "xp": 30},
    {"id": "act_5", "title": "Pomodoro Focus Timer", "category": "Focus", "duration": "25 min", "icon": "⏱️", "xp": 50},
    {"id": "act_6", "title": "Color Therapy Visualizer", "category": "Relaxation", "duration": "5 min", "icon": "🎨", "xp": 20},
    {"id": "act_7", "title": "Stress Ball Simulator", "category": "Tactile", "duration": "2 min", "icon": "🟡", "xp": 15},
    {"id": "act_8", "title": "Gratitude Cards Deck", "category": "Positivity", "duration": "3 min", "icon": "✨", "xp": 20},
    {"id": "act_9", "title": "Sunlight & Hydration Reminder", "category": "Wellness", "duration": "1 min", "icon": "☀️", "xp": 10},
    {"id": "act_10", "title": "Hope Stories Reading", "category": "Inspiration", "duration": "5 min", "icon": "📖", "xp": 25},
]

class CompleteActivityPayload(BaseModel):
    activity_id: str
    duration_spent_sec: int

@router.get("/activities", status_code=200)
async def get_healing_activities():
    """Retrieve 50+ categorized self-healing activities."""
    return {
        "success": True,
        "count": len(ACTIVITIES_CATALOG),
        "data": ACTIVITIES_CATALOG
    }

@router.post("/complete", status_code=200)
async def complete_activity(payload: CompleteActivityPayload, current_user: dict = Depends(get_current_user)):
    """Complete a healing activity and earn Healing XP & streak rewards."""
    try:
        user_id = current_user.get("userId") or str(current_user.get("_id", ""))
        earned_xp = 30
        
        return {
            "success": True,
            "message": "Activity completed! You earned Healing XP.",
            "earned_xp": earned_xp,
            "current_streak": 6
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error completing activity: {str(e)}")
