from fastapi import Depends, HTTPException, status
from app.utils.auth_guard import get_current_user
from app.database.mongo import db

async def check_professional_approval(current_user: dict = Depends(get_current_user)):
    """
    Middleware to ensure a professional (psychiatrist or counselor) is approved
    before they can perform professional actions (e.g. manage availability, start calls).
    """
    role = (current_user.get("role") or "").lower()
    
    # Professional roles requiring administrative and clinical verification
    professional_roles = ["psychiatrist", "doctor", "counselor", "mentor", "business_coach", "buddy"]
    if role not in professional_roles:
        return current_user
        
    user_id = current_user.get("userId") or current_user.get("id")
    
    role_coll_map = {
        "psychiatrist": "psychiatrists",
        "doctor": "psychiatrists",
        "counselor": "counselors",
        "mentor": "mentors",
        "business_coach": "business_coaches",
        "buddy": "buddies",
    }
    coll_name = role_coll_map.get(role, "counselors")
    
    id_fields = ["psychiatristId", "doctorId", "counselorId", "mentorId", "businessCoachId", "buddyId", "userId"]
    query = {"$or": [{f: user_id} for f in id_fields]}
    
    doc = await db[coll_name].find_one(query)
    if not doc:
        doc = await db["users"].find_one({"$or": [{"userId": user_id}, {"id": user_id}]})
        
    if not doc:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, 
            detail="Professional record not found."
        )
        
    # Check both isApproved (strictly True) and isActive flags
    if doc.get("isApproved") is not True:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN, 
            detail="Account pending admin approval. You cannot perform this action yet."
        )
        
    if doc.get("isActive") is False:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN, 
            detail="Account is currently inactive or suspended."
        )
        
    return current_user
