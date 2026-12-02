from fastapi import APIRouter, HTTPException, Depends
from typing import List
from datetime import datetime

from app.utils.dependencies import get_current_user

router = APIRouter(prefix="/api/feed", tags=["AI Wellness Feed"])

@router.get("/personalized", status_code=200)
async def get_personalized_wellness_feed(current_user: dict = Depends(get_current_user)):
    """Generate daily AI Personalized Wellness Feed based on mood, stress, and goals."""
    try:
        feed_items = [
            {
                "id": "feed_1",
                "type": "Quote",
                "title": "Daily Hope & Affirmation",
                "content": "\"Peace is not the absence of stress, but the presence of self-compassion within it.\"",
                "icon": "✨"
            },
            {
                "id": "feed_2",
                "type": "Exercise",
                "title": "4-7-8 Breathing for Immediate Calm",
                "duration": "3 min",
                "category": "Anxiety Relief",
                "icon": "🌬️"
            },
            {
                "id": "feed_3",
                "type": "Article",
                "title": "Unpacking Overthinking: How to Quiet Nighttime Anxiety",
                "read_time": "4 min read",
                "author": "Dr. Ananya Sharma",
                "icon": "📖"
            },
            {
                "id": "feed_4",
                "type": "Podcast",
                "title": "The Healing Power of Grounding Exercises",
                "duration": "12 min",
                "host": "Nivara Wellness Studio",
                "icon": "🎧"
            },
            {
                "id": "feed_5",
                "type": "Music",
                "title": "528Hz Solfeggio Deep Calm & DNA Healing Frequency",
                "duration": "20 min",
                "icon": "🎵"
            }
        ]

        return {
            "success": True,
            "count": len(feed_items),
            "feed": feed_items
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error generating personalized feed: {str(e)}")
