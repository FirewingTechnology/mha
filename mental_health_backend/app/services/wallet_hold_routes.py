from fastapi import APIRouter, Depends, HTTPException, Query
from typing import Dict, Any
from datetime import datetime
from bson import ObjectId
from app.database.mongo import db, wallet_holds_collection
from app.utils.dependencies import get_current_user
from app.services.wallet_service import get_wallet_balance, update_wallet_balance

router = APIRouter(prefix="/wallet/holds", tags=["Wallet Hold Engine"])

@router.post("/reserve")
async def reserve_funds(
    amount: float,
    reason: str,
    reference_id: str = Query(..., description="E.g., Live Session ID"),
    current_user: dict = Depends(get_current_user)
):
    """
    Reserves a portion of the user's available balance for an upcoming/ongoing live session.
    This uses a pseudo-transaction to ensure the user has enough balance and moves it to a 'held' state.
    """
    user_id = current_user.get("userId") or str(current_user.get("_id"))
    
    # 1. Deduct from ledger directly (throws ValueError if insufficient)
    try:
        await update_wallet_balance(user_id, -amount, reason=f"Reserved for {reason}")
    except ValueError:
        raise HTTPException(status_code=400, detail="Insufficient available balance to reserve funds")
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
    
    # 2. Create Hold Record
    hold_doc = {
        "userId": user_id,
        "amount": amount,
        "reason": reason,
        "referenceId": reference_id,
        "status": "reserved", # reserved, released, consumed
        "createdAt": datetime.utcnow()
    }
    result = await wallet_holds_collection.insert_one(hold_doc)
    
    return {
        "success": True,
        "message": "Funds reserved successfully",
        "holdId": str(result.inserted_id)
    }

@router.post("/release/{hold_id}")
async def release_funds(
    hold_id: str,
    current_user: dict = Depends(get_current_user)
):
    """
    Releases previously reserved funds back to the user's available balance (e.g., call disconnected without connecting).
    """
    try:
        obj_id = ObjectId(hold_id)
    except:
        raise HTTPException(status_code=400, detail="Invalid Hold ID")
        
    hold = await wallet_holds_collection.find_one({"_id": obj_id})
    if not hold:
        raise HTTPException(status_code=404, detail="Hold record not found")
        
    if hold["status"] != "reserved":
        raise HTTPException(status_code=400, detail=f"Cannot release hold in '{hold['status']}' state")
        
    # Mark hold as released
    await wallet_holds_collection.update_one(
        {"_id": obj_id},
        {"$set": {"status": "released", "updatedAt": datetime.utcnow()}}
    )
    
    # Return funds to available balance
    await update_wallet_balance(hold["userId"], hold["amount"], reason="Released held funds")
    
    return {"success": True, "message": "Funds released back to wallet"}

@router.post("/consume/{hold_id}")
async def consume_funds(
    hold_id: str,
    actual_amount: float,
    current_user: dict = Depends(get_current_user)
):
    """
    Consumes the reserved funds after the service is rendered.
    If actual_amount < reserved amount, the difference is released back.
    """
    try:
        obj_id = ObjectId(hold_id)
    except:
        raise HTTPException(status_code=400, detail="Invalid Hold ID")
        
    hold = await wallet_holds_collection.find_one({"_id": obj_id})
    if not hold:
        raise HTTPException(status_code=404, detail="Hold record not found")
        
    if hold["status"] != "reserved":
        raise HTTPException(status_code=400, detail=f"Cannot consume hold in '{hold['status']}' state")
        
    if actual_amount > hold["amount"]:
        raise HTTPException(status_code=400, detail="Cannot consume more than the reserved amount")
        
    # 1. Mark consumed
    await wallet_holds_collection.update_one(
        {"_id": obj_id},
        {"$set": {"status": "consumed", "consumedAmount": actual_amount, "updatedAt": datetime.utcnow()}}
    )
    
    # 2. Return partial difference if any
    difference = hold["amount"] - actual_amount
    if difference > 0:
        await update_wallet_balance(hold["userId"], difference, reason="Refunded unconsumed held funds")
        
    # Note: We do NOT need to generate a new debit transaction for the consumed amount,
    # because the full amount was already deducted from the ledger during the /reserve step.
    # By refunding the difference, the net ledger deduction equals actual_amount.
    
    return {"success": True, "message": "Funds consumed successfully", "refundedDifference": difference}
