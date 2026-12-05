from fastapi import APIRouter, Depends, HTTPException, Query
from datetime import datetime
from bson import ObjectId
from app.database.mongo import wallet_holds_collection
from app.utils.dependencies import get_current_user
from app.services.wallet_service import (
    get_user_id_aliases,
    update_wallet_balance,
    validate_monetary_amount,
)

router = APIRouter(prefix="/wallet/holds", tags=["Wallet Hold Engine"])


async def _ensure_hold_access(hold: dict, current_user: dict) -> None:
    """Enforce hold ownership or admin authorization."""
    role = (current_user.get("role") or "").lower()
    if role == "admin":
        return
    caller_id = current_user.get("userId") or str(current_user.get("_id", ""))
    aliases = set(await get_user_id_aliases(caller_id))
    aliases.add(str(current_user.get("_id", "")))
    if hold.get("userId") not in aliases:
        raise HTTPException(status_code=403, detail="Not authorized to access this wallet hold")


@router.post("/reserve")
async def reserve_funds(
    amount: float,
    reason: str,
    reference_id: str = Query(..., description="E.g., Live Session ID"),
    current_user: dict = Depends(get_current_user),
):
    """
    Reserves a positive portion of the user's available balance for an upcoming/ongoing live session.
    """
    try:
        amount_paise = validate_monetary_amount(amount, allow_zero=False)
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))

    normalized_inr = amount_paise / 100.0
    user_id = current_user.get("userId") or str(current_user.get("_id"))

    try:
        await update_wallet_balance(user_id, -normalized_inr, reason=f"Reserved for {reason}")
    except ValueError:
        raise HTTPException(status_code=400, detail="Insufficient available balance to reserve funds")
    except RuntimeError as e:
        raise HTTPException(status_code=503, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

    hold_doc = {
        "userId": user_id,
        "amount": normalized_inr,
        "amountPaise": amount_paise,
        "reason": reason,
        "referenceId": reference_id,
        "status": "reserved",
        "createdAt": datetime.utcnow(),
    }
    result = await wallet_holds_collection.insert_one(hold_doc)

    return {
        "success": True,
        "message": "Funds reserved successfully",
        "holdId": str(result.inserted_id),
    }


@router.post("/release/{hold_id}")
async def release_funds(
    hold_id: str,
    current_user: dict = Depends(get_current_user),
):
    """
    Atomically releases previously reserved funds back to the owning user's available balance.
    """
    try:
        obj_id = ObjectId(hold_id)
    except Exception:
        raise HTTPException(status_code=400, detail="Invalid Hold ID")

    hold = await wallet_holds_collection.find_one({"_id": obj_id})
    if not hold:
        raise HTTPException(status_code=404, detail="Hold record not found")

    await _ensure_hold_access(hold, current_user)

    updated = await wallet_holds_collection.find_one_and_update(
        {"_id": obj_id, "status": "reserved"},
        {"$set": {"status": "released", "updatedAt": datetime.utcnow()}},
    )
    if not updated:
        raise HTTPException(
            status_code=400,
            detail=f"Cannot release hold in '{hold['status']}' state",
        )

    await update_wallet_balance(hold["userId"], hold["amount"], reason="Released held funds")
    return {"success": True, "message": "Funds released back to wallet"}


@router.post("/consume/{hold_id}")
async def consume_funds(
    hold_id: str,
    actual_amount: float,
    current_user: dict = Depends(get_current_user),
):
    """
    Atomically consumes reserved funds after service delivery and refunds any unused remainder.
    """
    try:
        actual_paise = validate_monetary_amount(actual_amount, allow_zero=True)
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))

    try:
        obj_id = ObjectId(hold_id)
    except Exception:
        raise HTTPException(status_code=400, detail="Invalid Hold ID")

    hold = await wallet_holds_collection.find_one({"_id": obj_id})
    if not hold:
        raise HTTPException(status_code=404, detail="Hold record not found")

    await _ensure_hold_access(hold, current_user)

    reserved_paise = int(round(float(hold["amount"]) * 100))
    if actual_paise > reserved_paise:
        raise HTTPException(status_code=400, detail="Cannot consume more than the reserved amount")

    actual_inr = actual_paise / 100.0
    updated = await wallet_holds_collection.find_one_and_update(
        {"_id": obj_id, "status": "reserved"},
        {"$set": {"status": "consumed", "consumedAmount": actual_inr, "updatedAt": datetime.utcnow()}},
    )
    if not updated:
        raise HTTPException(
            status_code=400,
            detail=f"Cannot consume hold in '{hold['status']}' state",
        )

    diff_paise = reserved_paise - actual_paise
    difference = diff_paise / 100.0
    if diff_paise > 0:
        await update_wallet_balance(
            hold["userId"],
            difference,
            reason="Refunded unconsumed held funds",
        )

    return {"success": True, "message": "Funds consumed successfully", "refundedDifference": difference}
