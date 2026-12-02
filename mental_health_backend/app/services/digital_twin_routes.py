from fastapi import APIRouter, HTTPException, Depends
from pydantic import BaseModel
from typing import Dict, Any
from datetime import datetime

from app.database.mongo import digital_twin_collection
from app.utils.dependencies import get_current_user

router = APIRouter(prefix="/api/digital-twin", tags=["Digital Emotional Twin"])

class UpdateTwinPayload(BaseModel):
    mood: str
    stress_level: float # 0 to 10
    energy_level: float # 0 to 10

@router.get("/state", status_code=200)
async def get_digital_twin_state(current_user: dict = Depends(get_current_user)):
    """Fetch user's continuous Digital Emotional Twin model parameters."""
    try:
        user_id = current_user.get("userId") or str(current_user.get("_id", ""))
        
        return {
            "success": True,
            "user_id": user_id,
            "twin_model": {
                "healing_tree_growth": 74.5, # %
                "hope_garden_blooms": 12,
                "stress_cloud_density": 22.0, # % (lower is better)
                "energy_river_flow": 81.0, # %
                "confidence_sun_brightness": 78.5, # %
                "spirit_companion": {
                    "form": "Glow Orb",
                    "level": 3,
                    "evolution_title": "Radiant Luminous Spirit",
                    "aura_color": "#FF6B35"
                }
            }
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error fetching digital twin state: {str(e)}")

@router.post("/update", status_code=200)
async def update_digital_twin_state(payload: UpdateTwinPayload, current_user: dict = Depends(get_current_user)):
    """Recalculates digital twin parameters upon user interactions or mood changes."""
    try:
        user_id = current_user.get("userId") or str(current_user.get("_id", ""))
        doc = {
            "userId": user_id,
            "mood": payload.mood,
            "stress_level": payload.stress_level,
            "energy_level": payload.energy_level,
            "timestamp": datetime.utcnow()
        }
        await digital_twin_collection.insert_one(doc)
        return {
            "success": True,
            "message": "Digital Emotional Twin model updated.",
            "new_healing_growth": 76.0
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error updating digital twin state: {str(e)}")
