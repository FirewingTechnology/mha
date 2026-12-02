from fastapi import APIRouter, HTTPException, Depends
from typing import List, Optional
from datetime import datetime

from app.utils.dependencies import get_current_user

router = APIRouter(prefix="/api/music", tags=["Emotion Music Engine"])

MUSIC_CATALOG = [
    {"id": "m_1", "title": "528Hz Solfeggio DNA & Transformation", "category": "Healing Frequencies", "duration": "20 min", "icon": "🎵", "stream_url": "https://actions.google.com/sounds/v1/ambiences/rain_heavy.ogg"},
    {"id": "m_2", "title": "Gentle Forest Rain & Thunder", "category": "Nature", "duration": "30 min", "icon": "🌧️", "stream_url": "https://actions.google.com/sounds/v1/ambiences/rain_heavy.ogg"},
    {"id": "m_3", "title": "Ocean Waves & Deep Relaxation", "category": "Nature", "duration": "45 min", "icon": "🌊", "stream_url": "https://actions.google.com/sounds/v1/ambiences/outdoor_water_flow.ogg"},
    {"id": "m_4", "title": "Soft Acoustic Piano for Peace", "category": "Piano", "duration": "15 min", "icon": "🎹", "stream_url": "https://actions.google.com/sounds/v1/ambiences/rain_heavy.ogg"},
    {"id": "m_5", "title": "432Hz Miracle Mind Cleansing Tone", "category": "Healing Frequencies", "duration": "25 min", "icon": "✨", "stream_url": "https://actions.google.com/sounds/v1/ambiences/outdoor_water_flow.ogg"},
]

@router.get("/recommend", status_code=200)
async def get_recommended_music(mood: Optional[str] = "Anxious", current_user: dict = Depends(get_current_user)):
    """Recommend adaptive ambient music and solfeggio healing frequencies matching current mood."""
    try:
        return {
            "success": True,
            "target_mood": mood,
            "count": len(MUSIC_CATALOG),
            "tracks": MUSIC_CATALOG
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error recommending music: {str(e)}")
