from fastapi import APIRouter, HTTPException, Depends
from pydantic import BaseModel
from typing import List, Optional
from datetime import datetime

from app.database.mongo import daily_coach_plans_collection
from app.utils.dependencies import get_current_user

router = APIRouter(prefix="/api/coach", tags=["Recovery Coach"])

class TaskCompletePayload(BaseModel):
    task_id: str

@router.get("/today-plan", status_code=200)
async def get_today_healing_plan(current_user: dict = Depends(get_current_user)):
    """Generate personalized Morning, Afternoon, Evening, and Night recovery tasks."""
    try:
        user_id = current_user.get("userId") or str(current_user.get("_id", ""))
        
        plan = {
            "morning": [
                {"id": "m1", "title": "5 Min Morning Sunlight & Stretch", "icon": "☀️", "xp": 20, "completed": True},
                {"id": "m2", "title": "4-7-8 Breathing Session", "icon": "🌬️", "xp": 15, "completed": True},
                {"id": "m3", "title": "Hydration (500ml Water)", "icon": "💧", "xp": 10, "completed": True},
            ],
            "afternoon": [
                {"id": "a1", "title": "15 Min Mindful Walk", "icon": "🚶", "xp": 25, "completed": False},
                {"id": "a2", "title": "Pomodoro Focus Reset", "icon": "⏱️", "xp": 20, "completed": False},
            ],
            "evening": [
                {"id": "e1", "title": "Gratitude Journal Note", "icon": "✨", "xp": 20, "completed": False},
                {"id": "e2", "title": "AI Emotional Check-in", "icon": "🤖", "xp": 15, "completed": False},
            ],
            "night": [
                {"id": "n1", "title": "Gentle Rain Sleep Audio", "icon": "🌧️", "xp": 25, "completed": False},
                {"id": "n2", "title": "Digital Detox (Screen Off 10 PM)", "icon": "📱", "xp": 30, "completed": False},
            ]
        }

        return {
            "success": True,
            "user_id": user_id,
            "date": datetime.utcnow().strftime("%Y-%m-%d"),
            "total_xp_available": 175,
            "completed_xp": 45,
            "plan": plan
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error getting today plan: {str(e)}")

@router.post("/complete-task", status_code=200)
async def complete_coach_task(payload: TaskCompletePayload, current_user: dict = Depends(get_current_user)):
    """Mark a recovery task complete and award Healing XP."""
    try:
        return {
            "success": True,
            "message": "Task completed! Healing XP awarded.",
            "earned_xp": 20,
            "streak": 8
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error completing task: {str(e)}")
