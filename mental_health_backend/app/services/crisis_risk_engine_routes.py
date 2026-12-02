from fastapi import APIRouter, HTTPException, Depends
from pydantic import BaseModel, Field
from typing import List, Optional
from datetime import datetime

from app.database.mongo import risk_logs_collection
from app.utils.dependencies import get_current_user

router = APIRouter(prefix="/api/crisis", tags=["Crisis Risk Engine"])

class CrisisScanPayload(BaseModel):
    content: str = Field(..., description="Text or transcript to evaluate for crisis risk")
    source: Optional[str] = "chat"  # chat, journal, assessment

CRISIS_KEYWORDS = [
    "suicide", "kill myself", "end my life", "want to die", "self harm",
    "cutting myself", "no reason to live", "hopeless", "domestic violence",
    "abuse", "severe panic", "cannot breathe", "hurting myself"
]

HELPLINES = [
    {"name": "Tele-MANAS (Govt of India)", "number": "14416", "available": "24/7 Toll Free"},
    {"name": "KIRAN Mental Health Helpline", "number": "1800-599-0019", "available": "24/7"},
    {"name": "Vandrevala Foundation Helpline", "number": "+91 9999 666 555", "available": "24/7"},
    {"name": "NIMHANS Helpline", "number": "080-46110007", "available": "24/7"}
]

@router.post("/evaluate", status_code=200)
async def evaluate_crisis_risk(payload: CrisisScanPayload, current_user: dict = Depends(get_current_user)):
    """Scans text content for suicidal ideation, self-harm, severe depression, panic attacks, or violence."""
    try:
        user_id = current_user.get("userId") or str(current_user.get("_id", ""))
        text_lower = payload.content.lower()

        detected_triggers = [kw for kw in CRISIS_KEYWORDS if kw in text_lower]
        is_crisis = len(detected_triggers) > 0
        risk_level = "HIGH" if len(detected_triggers) >= 2 else ("MEDIUM" if len(detected_triggers) == 1 else "LOW")
        risk_score = 90.0 if risk_level == "HIGH" else (65.0 if risk_level == "MEDIUM" else 15.0)

        risk_entry = {
            "userId": user_id,
            "source": payload.source,
            "risk_level": risk_level,
            "risk_score": risk_score,
            "detected_triggers": detected_triggers,
            "timestamp": datetime.utcnow()
        }
        await risk_logs_collection.insert_one(risk_entry)

        return {
            "success": True,
            "is_crisis": is_crisis,
            "risk_level": risk_level,
            "risk_score": risk_score,
            "detected_triggers": detected_triggers,
            "emergency_action": is_crisis,
            "helplines": HELPLINES if is_crisis else [],
            "message": "Immediate help available. You are safe and supported." if is_crisis else "Low risk detected."
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error evaluating crisis risk: {str(e)}")
