from fastapi import APIRouter, Depends, HTTPException, Query
from typing import Dict, Any, List
from datetime import datetime
from bson import ObjectId
from app.database.mongo import db, courses_collection, communities_collection
from app.models.phase6_schemas import CourseBase, CommunityBase
from app.utils.dependencies import get_current_user

router = APIRouter(prefix="/api/creator", tags=["Creator Economy Engine"])

@router.post("/courses", response_model=dict)
async def publish_course(
    course: CourseBase,
    current_user: dict = Depends(get_current_user)
):
    """
    Expert publishes a new digital good (Course, PDF, Meditations).
    """
    if current_user.get("role") not in ["psychiatrist", "counselor", "buddy", "business_coach", "mentor", "doctor"]:
        raise HTTPException(status_code=403, detail="Only experts can publish creator content")
        
    expert_id = current_user.get("userId") or str(current_user.get("_id"))
    
    course_dict = course.dict()
    course_dict["expertId"] = expert_id
    course_dict["createdAt"] = datetime.utcnow()
    
    result = await courses_collection.insert_one(course_dict)
    
    return {
        "success": True,
        "message": "Course published successfully",
        "courseId": str(result.inserted_id)
    }

@router.get("/courses", response_model=List[dict])
async def list_published_courses(category: str = Query(None)):
    """
    Users fetch all published courses/PDFs to buy.
    """
    query = {"published": True}
    if category:
        query["category"] = category
        
    cursor = courses_collection.find(query).sort("createdAt", -1).limit(50)
    courses = await cursor.to_list(length=50)
    
    for c in courses:
        c["_id"] = str(c["_id"])
        
    return courses

@router.post("/communities", response_model=dict)
async def create_community(
    community: CommunityBase,
    current_user: dict = Depends(get_current_user)
):
    """
    Creates a new community space for users and experts.
    """
    creator_id = current_user.get("userId") or str(current_user.get("_id"))
    
    community_dict = community.dict()
    community_dict["creatorId"] = creator_id
    community_dict["createdAt"] = datetime.utcnow()
    
    result = await communities_collection.insert_one(community_dict)
    
    return {
        "success": True,
        "message": "Community created successfully",
        "communityId": str(result.inserted_id)
    }
    
@router.post("/live-stream/start")
async def start_live_broadcast(
    topic: str,
    is_premium: bool = False,
    current_user: dict = Depends(get_current_user)
):
    """
    Registers a Live Broadcast session. Returns stream keys or Zego IDs.
    """
    expert_id = current_user.get("userId") or str(current_user.get("_id"))
    
    # Mocking Live Stream ID Generation (in reality we integrate with Zego Cloud / WebRTC here)
    stream_id = f"stream_{expert_id}_{int(datetime.utcnow().timestamp())}"
    
    event_doc = {
        "expertId": expert_id,
        "streamId": stream_id,
        "topic": topic,
        "isPremium": is_premium,
        "status": "live",
        "startedAt": datetime.utcnow()
    }
    
    await db["events"].insert_one(event_doc)
    
    return {
        "success": True,
        "streamId": stream_id,
        "rtmpUrl": f"rtmp://live.nivara.co/app/{stream_id}"
    }
