from fastapi import APIRouter, Depends, HTTPException, Query
from typing import Dict, Any, List
from datetime import datetime
from bson import ObjectId
from app.database.mongo import db, enterprise_sponsors_collection
from app.models.phase6_schemas import EnterpriseSponsorBase
from app.utils.dependencies import get_current_user

router = APIRouter(prefix="/api/enterprise", tags=["Enterprise Platform"])

@router.post("/sponsors", response_model=dict)
async def create_corporate_sponsor(
    sponsor: EnterpriseSponsorBase,
    current_user: dict = Depends(get_current_user)
):
    """
    Registers a new Corporate Sponsor who will fund their employees' wallets.
    """
    # Assuming only Super Admin can create Corporate accounts
    if current_user.get("role") != "admin":
        raise HTTPException(status_code=403, detail="Only Admins can register corporate sponsors")
        
    sponsor_dict = sponsor.dict()
    sponsor_dict["createdAt"] = datetime.utcnow()
    
    result = await enterprise_sponsors_collection.insert_one(sponsor_dict)
    
    # Initialize a master wallet for the corporate sponsor
    await db["wallet"].insert_one({
        "userId": f"corp_{result.inserted_id}",
        "balance": sponsor.allocatedBudget,
        "isCorporate": True
    })
    
    return {
        "success": True,
        "message": "Corporate Sponsor created successfully",
        "sponsorId": str(result.inserted_id)
    }

@router.get("/dashboard/{sponsor_id}")
async def get_corporate_dashboard(
    sponsor_id: str,
    current_user: dict = Depends(get_current_user)
):
    """
    Returns anonymous wellness analytics for the corporate HR dashboard.
    """
    try:
        obj_id = ObjectId(sponsor_id)
    except:
        raise HTTPException(status_code=400, detail="Invalid sponsor ID")
        
    sponsor = await enterprise_sponsors_collection.find_one({"_id": obj_id})
    if not sponsor:
        raise HTTPException(status_code=404, detail="Sponsor not found")
        
    # Security: Ensure current_user is the assigned adminUserId for this corp
    if current_user.get("userId") != sponsor["adminUserId"] and current_user.get("role") != "admin":
        raise HTTPException(status_code=403, detail="Not authorized to view this dashboard")
        
    # Fetch master wallet balance
    master_wallet = await db["wallet"].find_one({"userId": f"corp_{sponsor_id}"})
    remaining_budget = float(master_wallet.get("balance", 0)) if master_wallet else 0.0
    
    # 1. Total employees linked to this corp 
    # (Mocked: In real implementation, users collection would have a corporateSponsorId field)
    active_employees = await db["users"].count_documents({"corporateSponsorId": sponsor_id})
    
    # 2. Anonymous session trends via Aggregation Pipeline on live_sessions
    # (Mocked: Joining sessions of users under this sponsor)
    mood_pipeline = [
        # {"$lookup": ... } to join users and filter by sponsor
        {"$match": {"status": "completed"}}, # Mocked global match for brevity
        {"$group": {"_id": "$professionalRole", "totalSessions": {"$sum": 1}}},
        {"$sort": {"totalSessions": -1}}
    ]
    cursor = db["live_sessions"].aggregate(mood_pipeline)
    popular_services = await cursor.to_list(length=5)
    
    return {
        "success": True,
        "companyName": sponsor["companyName"],
        "metrics": {
            "allocatedBudget": sponsor["allocatedBudget"],
            "remainingBudget": remaining_budget,
            "activeEmployees": active_employees,
            "popularServices": popular_services
        }
    }
