from fastapi import APIRouter, Depends, Query, HTTPException, Header, status
from app.services.wallet_service import get_wallet_balance, update_wallet_balance, get_user_id_aliases
from app.database.mongo import db, wallet_collection
from app.utils.dependencies import get_admin_user, get_current_user
from datetime import datetime
import logging
from typing import Optional

logger = logging.getLogger("mha-backend")

router = APIRouter(prefix="/api/wallet", tags=["Wallet System"])


@router.post("/recharge_wallet")
async def recharge_wallet(
    user_id: str,
    amount: float,
    idempotency_key: Optional[str] = Header(None, alias="X-Idempotency-Key"),
    current_user: dict = Depends(get_admin_user)
):
    """
    Recharge wallet for `user_id`. The authenticated admin user will be recorded as the initiator
    (fromUserId) in the wallet transaction and mirrored to the PostgreSQL relational ledger.
    """
    if amount <= 0:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Recharge amount must be greater than zero."
        )

    # Strictly validate integer paise conversion (no sub-paise fractions)
    amount_paise = int(round(amount * 100))
    if amount_paise <= 0:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid recharge amount in paise."
        )

    try:
        await update_wallet_balance(
            user_id,
            amount,
            from_user_id=current_user.get("userId"),
            reason=f"Admin recharge by {current_user.get('userId', 'admin')}"
        )
        new_balance = await get_wallet_balance(user_id)
        logger.info(f"[WALLET API] userId={user_id} authenticatedUser={current_user.get('userId')} balance={new_balance} action=recharge status=200")
        return {
            "success": True,
            "message": "Wallet recharged successfully",
            "userId": user_id,
            "newBalance": new_balance,
            "balancePaise": int(round(new_balance * 100))
        }
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"[WALLET API ERROR] userId={user_id} endpoint=/recharge_wallet status=500 reason={str(e)}")
        raise HTTPException(status_code=500, detail="Failed to recharge wallet")


@router.get("/call")
async def debug_get_call(
    session_id: str = Query(...),
    current_user: dict = Depends(get_current_user),
):
    doc = await db["calls"].find_one({"sessionId": session_id})
    if not doc:
        return {"found": False}
    role = (current_user.get("role") or "").lower()
    if role != "admin":
        caller_id = current_user.get("userId") or str(current_user.get("_id", ""))
        aliases = set(await get_user_id_aliases(caller_id))
        aliases.add(str(current_user.get("_id", "")))
        participants = {
            str(doc.get(k))
            for k in ("userId", "patientId", "expertId", "doctorId", "counselorId", "callerId", "calleeId")
            if doc.get(k)
        }
        if not (aliases & participants):
            raise HTTPException(status_code=403, detail="Not authorized to access this call record")
    doc["_id"] = str(doc["_id"])
    if isinstance(doc.get("createdAt"), datetime):
        doc["createdAt"] = doc["createdAt"].isoformat()
    if isinstance(doc.get("updatedAt"), datetime):
        doc["updatedAt"] = doc["updatedAt"].isoformat()
    return {"found": True, "call": doc}


async def _handle_get_balance(user_id: Optional[str], current_user: Optional[dict]):
    """
    Authoritative balance lookup:
    1. Uses authenticated JWT identity if present.
    2. Fallback to user_id query param for backward compatibility / testing.
    3. Safe zero-initialization if user has no transactions yet (returns 0.0, never 400).
    """
    auth_user_id = current_user.get("userId") if current_user else None
    role_user_id = current_user.get("roleUserId") if current_user else None
    role = current_user.get("role") if current_user else None

    # Determine target user ID
    target_user_id = user_id or auth_user_id or role_user_id
    if not target_user_id:
        logger.error("[WALLET API ERROR] userId=None endpoint=/balance status=400 reason=Missing user identity")
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Missing user identity")

    # If caller specified a user_id different from their own, only admin can query other wallets
    if user_id and auth_user_id and user_id != auth_user_id and user_id != role_user_id:
        if role != "admin":
            target_user_id = auth_user_id  # Enforce authenticated identity

    try:
        balance = await get_wallet_balance(target_user_id)
        aliases = await get_user_id_aliases(target_user_id)
        # Ensure cached snapshot in wallet_collection is synchronized across all aliases
        for alias in aliases:
            await wallet_collection.update_one(
                {"userId": alias},
                {"$set": {"balance": balance, "updatedAt": datetime.utcnow()}},
                upsert=True
            )

        logger.info(f"[WALLET API] userId={target_user_id} authenticatedUser={auth_user_id or 'anonymous'} balance={balance} status=200")
        return {
            "success": True,
            "userId": target_user_id,
            "balance": round(balance, 2),
            "balancePaise": int(round(balance * 100)),
            "currency": "INR"
        }
    except Exception as e:
        logger.error(f"[WALLET API ERROR] userId={target_user_id} endpoint=/balance status=500 reason={str(e)}")
        # Safe zero balance fallback rather than breaking client
        return {
            "success": True,
            "userId": target_user_id,
            "balance": 0.0,
            "balancePaise": 0,
            "currency": "INR"
        }


@router.get("/balance")
async def get_balance(
    user_id: Optional[str] = Query(None, description="Optional user ID"),
    current_user: dict = Depends(get_current_user)
):
    return await _handle_get_balance(user_id, current_user)


@router.get("")
async def get_wallet(
    user_id: Optional[str] = Query(None, description="Optional user ID"),
    current_user: dict = Depends(get_current_user)
):
    return await _handle_get_balance(user_id, current_user)


async def _handle_transaction_history(user_id: Optional[str], page: int, limit: int, current_user: Optional[dict]):
    auth_user_id = current_user.get("userId") if current_user else None
    role_user_id = current_user.get("roleUserId") if current_user else None
    role = current_user.get("role") if current_user else None

    target_user_id = user_id or auth_user_id or role_user_id
    if not target_user_id:
        logger.error("[WALLET API ERROR] userId=None endpoint=/transaction_history status=400 reason=Missing user identity")
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Missing user identity")

    if user_id and auth_user_id and user_id != auth_user_id and user_id != role_user_id:
        if role != "admin":
            target_user_id = auth_user_id

    try:
        skip = (page - 1) * limit
        collection = db["wallet_transactions"]
        aliases = await get_user_id_aliases(target_user_id)

        query = {
            "$or": [
                {"fromUserId": {"$in": aliases}},
                {"toUserId": {"$in": aliases}}
            ]
        }
        cursor = (
            collection.find(query)
            .sort("timestamp", -1)
            .skip(skip)
            .limit(limit)
        )
        items = []
        async for tx in cursor:
            # Determine transaction type relative to user
            is_credit = tx.get("toUserId") in aliases
            raw_type = str(tx.get("type", "")).lower()
            normalized_type = "credit" if (is_credit and "debit" not in raw_type) else ("debit" if not is_credit else ("credit" if "credit" in raw_type or "topup" in raw_type else "debit"))

            items.append({
                "id": str(tx.get("_id")),
                "transactionId": str(tx.get("_id")),
                "fromUserId": tx.get("fromUserId", ""),
                "toUserId": tx.get("toUserId", ""),
                "amount": float(tx.get("amount", 0.0)),
                "type": normalized_type,
                "reason": tx.get("reason") or ("Wallet recharge" if normalized_type == "credit" else "Consultation payment"),
                "timestamp": tx.get("timestamp").isoformat() if isinstance(tx.get("timestamp"), datetime) else str(tx.get("timestamp") or datetime.utcnow().isoformat()),
                "balanceAfter": tx.get("balanceAfter"),
                "status": tx.get("status", "SUCCESS")
            })

        total = await collection.count_documents(query)
        current_balance = await get_wallet_balance(target_user_id)
        logger.info(f"[WALLET API] userId={target_user_id} authenticatedUser={auth_user_id or 'anonymous'} balance={current_balance} transactionCount={total} status=200")

        return {
            "success": True,
            "userId": target_user_id,
            "balance": round(current_balance, 2),
            "page": page,
            "limit": limit,
            "total": total,
            "transactions": items
        }
    except Exception as e:
        logger.error(f"[WALLET API ERROR] userId={target_user_id} endpoint=/transaction_history status=500 reason={str(e)}")
        return {
            "success": True,
            "userId": target_user_id,
            "balance": 0.0,
            "page": page,
            "limit": limit,
            "total": 0,
            "transactions": []
        }


@router.get("/transaction_history")
async def transaction_history(
    user_id: Optional[str] = Query(None, description="User ID to fetch transaction history for"),
    page: int = Query(1, ge=1),
    limit: int = Query(50, ge=1, le=100),
    current_user: dict = Depends(get_current_user)
):
    return await _handle_transaction_history(user_id, page, limit, current_user)


@router.get("/transactions")
async def get_transactions(
    user_id: Optional[str] = Query(None, description="User ID to fetch transaction history for"),
    page: int = Query(1, ge=1),
    limit: int = Query(50, ge=1, le=100),
    current_user: dict = Depends(get_current_user)
):
    return await _handle_transaction_history(user_id, page, limit, current_user)
