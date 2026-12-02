from fastapi import APIRouter, Depends, HTTPException, Query
from typing import Dict, Any, List
from datetime import datetime, timedelta
from app.database.mongo import db
from app.utils.dependencies import get_current_user

router = APIRouter(prefix="/api/ai/recommendations", tags=["AI Matchmaking Engine"])

@router.get("/home_feed")
async def get_personalized_home_feed(
    current_user: dict = Depends(get_current_user)
):
    """
    Returns the personalized homepage for the user utilizing AI-driven heuristics 
    and MongoDB aggregations based on their history.
    """
    user_id = current_user.get("userId") or str(current_user.get("_id"))
    
    # 1. Continue Session (Recent Active Experts)
    history_cursor = db["wallet_transactions"].aggregate([
        {"$match": {"fromUserId": user_id, "type": "debit"}},
        {"$group": {"_id": "$toUserId", "lastSession": {"$max": "$timestamp"}}},
        {"$sort": {"lastSession": -1}},
        {"$limit": 3}
    ])
    recent_expert_ids = [doc["_id"] async for doc in history_cursor]
    
    # Mocking fetching the expert profiles (in reality, we'd lookup across collections)
    continue_sessions = []
    if recent_expert_ids:
        # Example fetching from a unified index or multiple collections
        for exp_id in recent_expert_ids:
            # We would fetch from counselors, psychiatrists, etc based on ID. 
            # For brevity, returning just the IDs indicating they are the "Continue Session" experts.
            continue_sessions.append({"expertId": exp_id, "matchedReason": "Recent Session"})
            
    # 2. Trending Experts (Global aggregation)
    trending_cursor = db["live_sessions"].aggregate([
        {"$match": {"status": "completed", "createdAt": {"$gte": datetime.utcnow() - timedelta(days=7)}}},
        {"$group": {"_id": "$professionalId", "score": {"$sum": 1}}},
        {"$sort": {"score": -1}},
        {"$limit": 5}
    ])
    trending_experts = [{"expertId": doc["_id"], "matchedReason": "Trending Globally"} async for doc in trending_cursor]

    # 3. AI Suggested Courses based on previous categories (Mocked recommendation logic)
    # Ideally would use Atlas Vector Search over user embeddings here.
    recommended_courses = await db["courses"].find({"published": True}).limit(3).to_list(length=3)
    for course in recommended_courses:
        course["_id"] = str(course["_id"])
        
    return {
        "success": True,
        "feed": {
            "continueSessions": continue_sessions,
            "trendingExperts": trending_experts,
            "recommendedCourses": recommended_courses,
            "suggestedCommunities": []
        }
    }

@router.post("/score")
async def generate_match_score(
    expert_id: str,
    current_user: dict = Depends(get_current_user)
):
    """
    Generates a compatibility match score between the user and the requested expert.
    Utilizes predefined AI heuristics (mocked here, but would use LLM scoring in prod).
    """
    user_id = current_user.get("userId") or str(current_user.get("_id"))
    
    # Insert AI Match Logic here (e.g., comparing user's preferred language, budget, past history)
    # Mock score Generation
    score = 0.85
    reasons = ["Matching Language", "Within Budget", "High Success Rate in your category"]
    
    match_doc = {
        "userId": user_id,
        "expertId": expert_id,
        "matchScore": score,
        "reasons": reasons,
        "generatedAt": datetime.utcnow()
    }
    
    await db["recommendations"].insert_one(match_doc)
    
    return {
        "success": True,
        "matchScore": score,
        "reasons": reasons
    }
