from fastapi import APIRouter, Depends, Body
from pydantic import BaseModel, Field
from typing import List, Optional, Dict, Any
from datetime import datetime, timedelta
from pytz import timezone
from app.utils.auth_guard import get_current_user
from app.database.mongo import db
from app.utils.error_response import error_response
import traceback

router = APIRouter(prefix="/api/wellness", tags=["Wellness"])
wellness_collection = db["wellness_logs"]

class TaskItem(BaseModel):
    task: str
    done: bool
    icon: Optional[str] = None
    color: Optional[str] = None

class WellnessLogRequest(BaseModel):
    mood: int = Field(..., description="0=Great, 1=Good, 2=Calm, 3=Low, 4=Anxious")
    sleepHours: float
    energyLevel: float
    symptoms: List[str]
    dailyTasks: List[TaskItem]

@router.post("/log")
async def save_wellness_log(
    payload: WellnessLogRequest = Body(...),
    current_user: dict = Depends(get_current_user)
):
    try:
        user_id = current_user.get("userId")
        today_str = datetime.now(timezone("Asia/Kolkata")).strftime("%Y-%m-%d")
        
        # Calculate streak logic
        existing_today = await wellness_collection.find_one({
            "userId": user_id,
            "dateStr": today_str
        })
        
        yesterday = (datetime.now(timezone("Asia/Kolkata")) - timedelta(days=1)).strftime("%Y-%m-%d")
        existing_yesterday = await wellness_collection.find_one({
            "userId": user_id,
            "dateStr": yesterday
        })
        
        current_streak = 0
        if existing_yesterday:
            current_streak = existing_yesterday.get("streak", 0)
        
        new_streak = current_streak + 1 if not existing_today else existing_today.get("streak", 1)
        if not existing_yesterday and not existing_today:
            new_streak = 1 # Start of new streak

        log_data = {
            "userId": user_id,
            "dateStr": today_str,
            "mood": payload.mood,
            "sleepHours": payload.sleepHours,
            "energyLevel": payload.energyLevel,
            "symptoms": payload.symptoms,
            "dailyTasks": [t.model_dump() for t in payload.dailyTasks] if hasattr(payload.dailyTasks[0], 'model_dump') else [t.dict() for t in payload.dailyTasks] if payload.dailyTasks else [],
            "streak": new_streak,
            "updatedAt": datetime.utcnow()
        }

        # Upsert log for today
        await wellness_collection.update_one(
            {"userId": user_id, "dateStr": today_str},
            {"$set": log_data, "$setOnInsert": {"createdAt": datetime.utcnow()}},
            upsert=True
        )

        return {"success": True, "message": "Wellness log saved", "data": {"streak": new_streak}}
    except Exception as e:
        traceback.print_exc()
        return error_response(500, "Error saving wellness log", str(e))

@router.get("/summary")
async def get_wellness_summary(current_user: dict = Depends(get_current_user)):
    try:
        user_id = current_user.get("userId")
        today_str = datetime.now(timezone("Asia/Kolkata")).strftime("%Y-%m-%d")
        
        today_log = await wellness_collection.find_one({"userId": user_id, "dateStr": today_str}, {"_id": 0})
        
        streak = 0
        if today_log:
            streak = today_log.get("streak", 0)
        else:
            yesterday = (datetime.now(timezone("Asia/Kolkata")) - timedelta(days=1)).strftime("%Y-%m-%d")
            yesterday_log = await wellness_collection.find_one({"userId": user_id, "dateStr": yesterday})
            if yesterday_log:
                streak = yesterday_log.get("streak", 0)

        weekly_stats = []
        for i in range(6, -1, -1):
            target_date = datetime.now(timezone("Asia/Kolkata")) - timedelta(days=i)
            target_str = target_date.strftime("%Y-%m-%d")
            log = await wellness_collection.find_one({"userId": user_id, "dateStr": target_str})
            
            day_name = target_date.strftime("%a")
            total = 0
            done = 0
            if log and log.get("dailyTasks"):
                total = len(log["dailyTasks"])
                done = sum(1 for t in log["dailyTasks"] if t.get("done"))
            elif not log:
                # Fallback default visual scale so the graph isn't entirely flat
                total = 3
                done = 0
            
            mood = log.get("mood") if log else None
                
            weekly_stats.append({
                "dateStr": target_str,
                "day": day_name,
                "total": total,
                "done": done,
                "mood": mood,
                "isToday": i == 0
            })

        return {
            "success": True, 
            "data": {
                "todayLog": today_log,
                "streak": streak,
                "weeklyStats": weekly_stats
            }
        }
    except Exception as e:
        traceback.print_exc()
        return error_response(500, "Error fetching wellness summary", str(e))
