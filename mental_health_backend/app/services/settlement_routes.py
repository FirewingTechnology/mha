from fastapi import APIRouter, Depends, HTTPException, Query
from typing import List, Dict, Any
from datetime import datetime
from bson import ObjectId
from app.database.mongo import settlements_collection, db
from app.models.phase5_schemas import SettlementCreate, SettlementResponse
from app.utils.dependencies import get_current_user, get_admin_user

router = APIRouter(prefix="/api/settlements", tags=["Settlement Engine"])

@router.post("/request", response_model=dict)
async def request_settlement(
    request: SettlementCreate,
    current_user: dict = Depends(get_current_user)
):
    """
    Professional requests a settlement payout.
    Validates balance via wallet collection.
    """
    if current_user.get("role") not in ["psychiatrist", "counselor", "buddy", "business_coach", "mentor", "doctor"]:
        raise HTTPException(status_code=403, detail="Only professionals can request settlements")
        
    professional_id = current_user.get("userId") or str(current_user.get("_id"))
    
    # 1. Check if they already have a pending settlement
    existing = await settlements_collection.find_one({
        "professionalId": professional_id,
        "status": {"$in": ["pending", "processing"]}
    })
    
    if existing:
        raise HTTPException(status_code=400, detail="You already have a pending settlement request.")
        
    # 2. Check wallet balance (dummy check for now, should lock funds via wallet_hold in Phase 5 part 3)
    wallet = await db["wallet"].find_one({"userId": professional_id})
    balance = float(wallet.get("balance", 0)) if wallet else 0.0
    
    if balance < request.amount:
        raise HTTPException(status_code=400, detail="Insufficient wallet balance for this settlement amount.")
        
    # 3. Create settlement
    settlement_dict = request.dict()
    settlement_dict["professionalId"] = professional_id
    settlement_dict["status"] = "pending"
    settlement_dict["requestedAt"] = datetime.utcnow()
    
    # Optional: Calculate TDS and GST if not passed (would normally come from commission engine)
    
    result = await settlements_collection.insert_one(settlement_dict)
    
    return {
        "success": True,
        "message": "Settlement requested successfully",
        "settlementId": str(result.inserted_id)
    }

@router.get("/history", response_model=List[SettlementResponse])
async def get_settlement_history(
    current_user: dict = Depends(get_current_user),
    skip: int = Query(0, ge=0),
    limit: int = Query(50, le=100)
):
    """
    Get settlement history for the current professional.
    """
    professional_id = current_user.get("userId") or str(current_user.get("_id"))
    cursor = settlements_collection.find({"professionalId": professional_id}).sort("requestedAt", -1).skip(skip).limit(limit)
    history = await cursor.to_list(length=limit)
    
    # Format ObjectId to string for Pydantic
    for item in history:
        item["_id"] = str(item["_id"])
        
    return history

@router.put("/admin/approve/{settlement_id}")
async def admin_approve_settlement(
    settlement_id: str,
    transaction_id: str = Query(...),
    admin_user: dict = Depends(get_admin_user)
):
    """
    Admin approves the settlement and marks it completed.
    This triggers the actual deduction from the wallet collection.
    """
    try:
        obj_id = ObjectId(settlement_id)
    except:
        raise HTTPException(status_code=400, detail="Invalid settlement ID")
        
    settlement = await settlements_collection.find_one({"_id": obj_id})
    if not settlement:
        raise HTTPException(status_code=404, detail="Settlement not found")
        
    if settlement["status"] != "pending":
        raise HTTPException(status_code=400, detail="Settlement is not in pending state")
        
    # Start transaction-like behavior to deduct from wallet (ideally using Mongo Transactions)
    # Deduct wallet
    wallet = await db["wallet"].find_one({"userId": settlement["professionalId"]})
    if not wallet or float(wallet.get("balance", 0)) < settlement["amount"]:
        raise HTTPException(status_code=400, detail="Professional does not have enough balance to approve this settlement.")
    
    # Update wallet
    await db["wallet"].update_one(
        {"userId": settlement["professionalId"]},
        {"$inc": {"balance": -settlement["amount"]}}
    )
    
    # Log transaction
    await db["wallet_transactions"].insert_one({
        "userId": settlement["professionalId"],
        "fromUserId": "ADMIN_SYSTEM",
        "toUserId": settlement["professionalId"],
        "amount": settlement["amount"],
        "type": "debit",
        "reason": "Settlement Payout",
        "transactionId": transaction_id,
        "timestamp": datetime.utcnow()
    })
        
    # Mark completed
    await settlements_collection.update_one(
        {"_id": obj_id},
        {"$set": {
            "status": "completed",
            "transactionId": transaction_id,
            "processedAt": datetime.utcnow(),
            "adminNotes": f"Approved by {admin_user.get('email')}"
        }}
    )
    
    return {"success": True, "message": "Settlement approved and wallet deducted."}
