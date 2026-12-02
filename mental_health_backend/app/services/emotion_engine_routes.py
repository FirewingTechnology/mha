from fastapi import APIRouter, HTTPException, Depends
from pydantic import BaseModel, Field
from typing import List, Optional, Dict, Any
from datetime import datetime
from bson import ObjectId

from app.database.mongo import emotional_memory_collection, user_assessments_collection
from app.utils.dependencies import get_current_user

router = APIRouter(prefix="/api/emotion", tags=["Emotion Engine"])

class EmotionLogPayload(BaseModel):
    emotion: str = Field(..., description="Current mood or emotion (e.g., Happy, Anxious, Sad, Heartbroken)")
    intensity: Optional[float] = 0.5  # 0.0 to 1.0
    voice_sentiment: Optional[str] = None
    typing_speed_wpm: Optional[float] = None
    trigger: Optional[str] = None

class EmotionMemoryResponse(BaseModel):
    user_id: str
    emotion_score: float
    recovery_score: float
    risk_score: float
    healing_score: float
    confidence_score: float
    burnout_score: float
    recent_emotions: List[Dict[str, Any]]
    dominant_mood: str
    ai_insight: str

@router.post("/log", status_code=201)
async def log_emotion(payload: EmotionLogPayload, current_user: dict = Depends(get_current_user)):
    """Log real-time user emotional state, voice sentiment, or typing speed metrics."""
    try:
        user_id = current_user.get("userId") or str(current_user.get("_id", ""))
        doc = {
            "userId": user_id,
            "emotion": payload.emotion,
            "intensity": payload.intensity,
            "voice_sentiment": payload.voice_sentiment,
            "typing_speed_wpm": payload.typing_speed_wpm,
            "trigger": payload.trigger,
            "timestamp": datetime.utcnow()
        }
        await emotional_memory_collection.insert_one(doc)
        return {
            "success": True,
            "message": "Emotional state logged successfully",
            "emotion": payload.emotion
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error logging emotion: {str(e)}")

@router.get("/memory", status_code=200)
async def get_emotion_memory(current_user: dict = Depends(get_current_user)):
    """Retrieve long-term emotional memory and trends for the current user."""
    try:
        user_id = current_user.get("userId") or str(current_user.get("_id", ""))
        logs = []
        async for doc in emotional_memory_collection.find({"userId": user_id}).sort("timestamp", -1).limit(30):
            doc["id"] = str(doc["_id"])
            del doc["_id"]
            logs.append(doc)
        
        dominant = logs[0]["emotion"] if logs else "Calm"
        
        return {
            "success": True,
            "user_id": user_id,
            "dominant_mood": dominant,
            "total_logs": len(logs),
            "recent_logs": logs,
            "ai_memory_summary": f"User's primary emotion recently is {dominant}. Showing active emotional engagement."
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error fetching emotion memory: {str(e)}")

@router.get("/scores", status_code=200)
async def get_emotion_scores(current_user: dict = Depends(get_current_user)):
    """Calculates dynamic emotional, recovery, risk, healing, confidence, and burnout scores."""
    try:
        user_id = current_user.get("userId") or str(current_user.get("_id", ""))
        
        # Aggregate recent emotion logs
        logs = []
        async for doc in emotional_memory_collection.find({"userId": user_id}).sort("timestamp", -1).limit(20):
            logs.append(doc)

        anxious_or_sad_count = sum(1 for l in logs if l.get("emotion") in ["Sad", "Anxious", "Heartbroken", "Exhausted", "Lonely"])
        total = max(len(logs), 1)
        stress_ratio = anxious_or_sad_count / total

        emotion_score = round(max(30.0, 90.0 - (stress_ratio * 40.0)), 1)
        recovery_score = round(min(98.0, 65.0 + (len(logs) * 1.5)), 1)
        risk_score = round(min(95.0, stress_ratio * 50.0 + 10.0), 1)
        healing_score = round(min(100.0, 70.0 + (len(logs) * 1.2)), 1)
        confidence_score = round(max(40.0, 85.0 - (stress_ratio * 20.0)), 1)
        burnout_score = round(min(90.0, stress_ratio * 60.0 + 15.0), 1)

        return {
            "success": True,
            "user_id": user_id,
            "scores": {
                "emotion_score": emotion_score,
                "recovery_score": recovery_score,
                "risk_score": risk_score,
                "healing_score": healing_score,
                "confidence_score": confidence_score,
                "burnout_score": burnout_score
            }
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error calculating emotion scores: {str(e)}")
