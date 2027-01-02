"""
wallet_service.py — NIVARA Wallet Service (Single Owner)
=========================================================
All wallet business logic lives here.

Extracted from chat_routes.py to give Wallet its own module.

Consumers:
  - app/services/chat_routes.py       (per-message & per-call billing)
  - app/services/wallet_routes.py     (REST recharge & balance endpoints)
  - app/services/live_session_routes.py (Live Session billing)
  - app/services/zego_socket.py       (call billing events)

DO NOT add wallet logic anywhere else.
"""

import asyncio
import logging
import math
import os
import uuid
from datetime import datetime
from typing import Optional, List, Set
from bson import ObjectId

from app.database.mongo import wallet_collection, db as mongo_db
from app.database.redis_client import redis_manager

logger = logging.getLogger("mha-backend")
_LOCAL_WALLET_LOCKS: dict[str, asyncio.Lock] = {}
MAX_WALLET_TX_INR = 10_000_000.0


def _get_local_wallet_lock(user_id: str) -> asyncio.Lock:
    lock = _LOCAL_WALLET_LOCKS.get(user_id)
    if lock is None:
        lock = asyncio.Lock()
        _LOCAL_WALLET_LOCKS[user_id] = lock
    return lock


def validate_monetary_amount(amount: float, *, allow_zero: bool = False) -> int:
    """Validate an INR amount and return exact integer paise."""
    if isinstance(amount, bool) or not isinstance(amount, (int, float)):
        raise ValueError("Monetary amount must be a valid number")
    if math.isnan(amount) or math.isinf(amount):
        raise ValueError("Monetary amount must be finite")
    if allow_zero:
        if amount < 0:
            raise ValueError("Monetary amount cannot be negative")
    else:
        if amount <= 0:
            raise ValueError("Monetary amount must be greater than zero")
    if amount > MAX_WALLET_TX_INR:
        raise ValueError("Monetary amount exceeds maximum allowed limit")
    paise = int(round(amount * 100))
    if abs(amount * 100 - paise) > 1e-4:
        raise ValueError("Monetary amount cannot have sub-paise precision")
    if not allow_zero and paise <= 0:
        raise ValueError("Monetary amount must be at least 1 paisa")
    return paise


# =============================================================
# get_user_id_aliases — resolves all identity keys for a user
# =============================================================

async def get_user_id_aliases(user_id: str) -> List[str]:
    """
    Given an identifier (e.g. Mongo ObjectId string, patientId 'MHA-P...', doctorId, counselorId, etc.),
    returns all equivalent alias IDs for that user from the database.
    """
    if not user_id:
        return []
    
    aliases: Set[str] = {str(user_id)}
    
    query_or = [
        {"userId": user_id},
        {"patientId": user_id},
        {"doctorId": user_id},
        {"counselorId": user_id},
        {"mentorId": user_id},
        {"buddyId": user_id},
        {"email": user_id},
    ]
    try:
        query_or.append({"_id": ObjectId(user_id)})
    except Exception:
        pass
        
    collections = [
        mongo_db["patients"],
        mongo_db["users"],
        mongo_db["psychiatrists"],
        mongo_db["counselors"],
        mongo_db["mentors"],
        mongo_db["buddies"],
    ]
    
    for coll in collections:
        try:
            doc = await coll.find_one({"$or": query_or})
            if doc:
                if "_id" in doc:
                    aliases.add(str(doc["_id"]))
                for key in ["userId", "patientId", "doctorId", "counselorId", "mentorId", "buddyId"]:
                    val = doc.get(key)
                    if val:
                        aliases.add(str(val))
        except Exception:
            pass

    return list(aliases)


# =============================================================
# get_wallet_balance — aggregates wallet_transactions
# =============================================================

async def get_wallet_balance(user_id: str) -> float:
    """
    Return the current wallet balance for a user.
    Uses wallet_transactions as the source of truth (append-only ledger).
    The `wallet` collection is a cached snapshot updated after each transaction.
    """
    aliases = await get_user_id_aliases(user_id)
    pipeline = [
        {"$match": {"$or": [{"toUserId": {"$in": aliases}}, {"fromUserId": {"$in": aliases}}]}},
        {"$group": {
            "_id": None,
            "total_credits": {"$sum": {"$cond": [{"$in": ["$toUserId", aliases]}, "$amount", 0]}},
            "total_debits":  {"$sum": {"$cond": [{"$in": ["$fromUserId", aliases]}, "$amount", 0]}},
        }},
    ]
    result = await mongo_db["wallet_transactions"].aggregate(pipeline).to_list(1)
    if not result:
        return 0.0
    return float(result[0].get("total_credits", 0) - result[0].get("total_debits", 0))


# =============================================================
# update_wallet_balance — atomic Redis-locked transaction writer
# =============================================================

async def update_wallet_balance(
    user_id: str,
    amount: float,
    *,
    to_user_id: str = None,
    from_user_id: str = None,
    reason: str = None,
    tx_type: str = None,
    emit_socket_event: bool = True,
) -> float:
    """
    Debit or credit a user's wallet.

    - amount > 0  → credit (add money)
    - amount < 0  → debit  (remove money)

    Uses a Redis distributed lock to prevent race conditions across
    multiple server instances. Falls back gracefully if Redis is down.

    Returns the new balance after the transaction.

    Raises ValueError if the debit would cause a negative balance.
    """
    amount_paise = validate_monetary_amount(abs(amount), allow_zero=False)
    normalized_abs_inr = amount_paise / 100.0
    signed_amount = -normalized_abs_inr if amount < 0 else normalized_abs_inr

    redis = await redis_manager.get_client()
    lock_key = f"wallet:{user_id}"
    lock = None
    env = os.getenv("ENVIRONMENT", "development").lower()

    if redis:
        try:
            lock = redis.lock(lock_key, timeout=10, blocking_timeout=5)
            acquired = await lock.acquire()
            if not acquired:
                raise RuntimeError("Wallet lock acquisition timed out")
        except RuntimeError:
            raise
        except Exception as lock_err:
            raise RuntimeError(f"Wallet distributed lock failure: {lock_err}") from lock_err
    elif env in ("production", "prod", "staging"):
        raise RuntimeError("Redis distributed lock unavailable in non-development environment")

    local_lock = _get_local_wallet_lock(user_id)
    async with local_lock:
        try:
            if signed_amount < 0:
                current_balance = await get_wallet_balance(user_id)
                current_paise = int(round(current_balance * 100))
                if current_paise < amount_paise:
                    raise ValueError("Insufficient wallet balance")

            if signed_amount < 0:
                sender_id = user_id
                receiver_id = to_user_id or from_user_id or "platform"
                transaction_type = tx_type or "CONSULTATION_DEBIT"
            else:
                sender_id = from_user_id or "platform"
                receiver_id = user_id
                transaction_type = tx_type or "TOPUP"

            tx_doc = {
                "fromUserId": sender_id,
                "toUserId":   receiver_id,
                "amount":     normalized_abs_inr,
                "amountPaise": amount_paise,
                "type":       transaction_type,
                "reason":     reason or ("Wallet recharge" if signed_amount > 0 else "Wallet deduction"),
                "timestamp":  datetime.utcnow(),
            }
            await mongo_db["wallet_transactions"].insert_one(tx_doc)
            new_balance = await get_wallet_balance(user_id)
            outbox_tx_ref = str(tx_doc.get("_id", uuid.uuid4()))

            # Update cached snapshot across all user aliases
            aliases = await get_user_id_aliases(user_id)
            for alias in aliases:
                await wallet_collection.update_one(
                    {"userId": alias},
                    {"$set": {"balance": new_balance, "updatedAt": datetime.utcnow()}},
                    upsert=True,
                )

            # Durably record event in MongoDB Outbox to eliminate crash divergence
            outbox_event_id = None
            try:
                from app.db.mongo_outbox.outbox_manager import mongo_outbox_manager
                outbox_event_id = await mongo_outbox_manager.enqueue_event(
                    event_type="wallet.credit" if signed_amount > 0 else "wallet.debit",
                    aggregate_type="wallet",
                    aggregate_id=user_id,
                    payload={
                        "user_id": user_id,
                        "amount_paise": amount_paise,
                        "reference_id": outbox_tx_ref,
                        "transaction_type": transaction_type,
                        "reason": reason or ("Wallet recharge" if signed_amount > 0 else "Wallet deduction"),
                    },
                    idempotency_key=outbox_tx_ref
                )
            except Exception as outbox_err:
                logger.warning(f"[WalletService] MongoDB outbox enqueue warning: {outbox_err}")

            # Shadow sync to PostgreSQL wallet ledger
            try:
                from app.db.dual_write.sync_manager import dual_write_manager
                if signed_amount > 0:
                    synced = await dual_write_manager.sync_wallet_credit(
                        user_custom_id=user_id,
                        amount_paise=amount_paise,
                        reference_id=outbox_tx_ref,
                        reason=reason or "TOPUP"
                    )
                else:
                    from app.db.postgres import session as pg_session
                    from app.db.postgres.repositories.user_repository import UserRepository
                    from app.db.postgres.repositories.wallet_repository import WalletRepository
                    async with pg_session.AsyncSessionLocal() as pg_s:
                        u_repo = UserRepository(pg_s)
                        w_repo = WalletRepository(pg_s)
                        u = await u_repo.resolve_user_flexible(user_id)
                        synced = False
                        if u:
                            await w_repo.debit_wallet_atomic(
                                user_id=u.id,
                                amount_paise=amount_paise,
                                reference_id=outbox_tx_ref,
                                transaction_type=transaction_type,
                                reason=reason or "DEBIT"
                            )
                            await pg_s.commit()
                            synced = True

                # If immediate sync succeeded, acknowledge the MongoDB outbox record
                if synced and outbox_event_id:
                    try:
                        from app.db.mongo_outbox.outbox_manager import mongo_outbox_manager
                        await mongo_outbox_manager.mark_processed(outbox_event_id)
                    except Exception:
                        pass
            except Exception as pg_sync_err:
                logger.warning(f"[WalletService] Shadow sync to PostgreSQL ledger: {pg_sync_err}")
        finally:
            if lock:
                try:
                    if await lock.owned():
                        await lock.release()
                except Exception:
                    pass

    # Emit Socket.IO events so frontend balance updates in real-time.
    # Import sio lazily to avoid circular import (chat_routes imports this module).
    if emit_socket_event:
        try:
            from app.services.chat_routes import sio
            async def _bg_emit():
                try:
                    aliases = await get_user_id_aliases(user_id)
                    for alias in aliases:
                        if amount > 0:
                            await asyncio.wait_for(sio.emit("wallet_recharged", {
                                "newBalance": new_balance,
                                "amount":     amount,
                                "message":    f"₹{amount} added to your wallet successfully!",
                            }, room=f"user:{alias}"), timeout=0.5)
                            await asyncio.wait_for(sio.emit("wallet.updated", {
                                "balance": new_balance,
                                "newBalance": new_balance
                            }, room=f"user:{alias}"), timeout=0.5)
                            await asyncio.wait_for(sio.emit("wallet_updated", {
                                "balance": new_balance,
                                "newBalance": new_balance
                            }, room=f"user:{alias}"), timeout=0.5)
                        else:
                            await asyncio.wait_for(sio.emit("balance_deducted", {
                                "newBalance": new_balance,
                                "amount":     abs(amount),
                                "message":    f"₹{abs(amount)} deducted from your wallet",
                            }, room=f"user:{alias}"), timeout=0.5)
                            await asyncio.wait_for(sio.emit("wallet.updated", {
                                "balance": new_balance,
                                "newBalance": new_balance
                            }, room=f"user:{alias}"), timeout=0.5)
                            await asyncio.wait_for(sio.emit("wallet_updated", {
                                "balance": new_balance,
                                "newBalance": new_balance
                            }, room=f"user:{alias}"), timeout=0.5)

                    # REAL-TIME ASTROTALK DYNAMIC TIMER INCREASE ON TOP-UP
                    if amount > 0:
                        active_sess = await mongo_db["live_sessions"].find_one({
                            "userId": {"$in": aliases},
                            "status": {"$in": ["ACTIVE", "active", "CONNECTING", "connecting", "initiated"]}
                        })
                        if active_sess:
                            from app.services.live_session_routes import calculate_session_tick
                            tick_payload = await calculate_session_tick(active_sess, current_user_balance=new_balance)
                            sess_id = str(active_sess.get("sessionId") or active_sess.get("_id"))
                            for alias in aliases:
                                await sio.emit("consultation_tick", tick_payload, room=f"user:{alias}")
                            await sio.emit("consultation_tick", tick_payload, room=f"consultation:{sess_id}")
                            await sio.emit("consultation_tick", tick_payload, room=sess_id)
                except Exception:
                    pass
            asyncio.create_task(_bg_emit())
        except Exception:
            pass  # Socket.IO emit failure must never crash a billing transaction

    return new_balance

# =============================================================
# Wallet Holds for Live Sessions
# =============================================================
import uuid

async def create_wallet_hold(user_id: str, amount: float, reason: str = "Session Reserve") -> str:
    """Reserves wallet balance by deducting it and creating a hold record."""
    hold_id = str(uuid.uuid4())
    # This will raise ValueError if insufficient balance
    await update_wallet_balance(user_id, -amount, reason=reason, emit_socket_event=True)
    
    hold_doc = {
        "holdId": hold_id,
        "userId": user_id,
        "amount": amount,
        "status": "active",
        "debitedUpfront": True,
        "createdAt": datetime.utcnow()
    }
    await mongo_db["wallet_holds"].insert_one(hold_doc)
    return hold_id

async def release_wallet_hold(hold_id: str, reason: str = "Hold Released"):
    """Atomically releases an active hold; only refunds wallet balance if debited upfront."""
    hold = await mongo_db["wallet_holds"].find_one_and_update(
        {"holdId": hold_id, "status": "active"},
        {"$set": {"status": "released", "updatedAt": datetime.utcnow()}},
    )
    if not hold:
        return
    if hold.get("debitedUpfront") is True and float(hold.get("amount", 0.0)) > 0:
        await update_wallet_balance(hold["userId"], hold["amount"], reason=reason, emit_socket_event=True)

async def commit_wallet_hold(hold_id: str, actual_cost: float, reason: str = "Session completed"):
    """Atomically commits a hold, reconciling the actual cost versus reserved amount."""
    actual_paise = validate_monetary_amount(actual_cost, allow_zero=True)
    actual_inr = actual_paise / 100.0
    hold = await mongo_db["wallet_holds"].find_one_and_update(
        {"holdId": hold_id, "status": "active"},
        {"$set": {"status": "committed", "actualCost": actual_inr, "updatedAt": datetime.utcnow()}},
    )
    if not hold:
        return
    reserved_paise = int(round(float(hold["amount"]) * 100))
    diff_paise = reserved_paise - actual_paise
    if diff_paise > 0:
        await update_wallet_balance(hold["userId"], diff_paise / 100.0, reason=f"{reason} (Refund)", emit_socket_event=True)
    elif diff_paise < 0:
        try:
            await update_wallet_balance(hold["userId"], diff_paise / 100.0, reason=f"{reason} (Extra)", emit_socket_event=True)
        except ValueError as err:
            logger.warning(f"[WalletService] Shortfall on commit_wallet_hold hold={hold_id}: {err}")

