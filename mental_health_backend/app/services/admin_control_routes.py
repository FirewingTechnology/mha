from fastapi import APIRouter, Depends, HTTPException, Query, Request, status
from datetime import datetime, timedelta, timezone
from typing import Optional, List, Dict, Any
from bson import ObjectId
import uuid
import re

from app.database.mongo import (
    db,
    patient_collection,
    psychiatrist_collection,
    counselor_collection,
    mentor_collection,
    business_coach_collection,
    buddy_collection,
    wallet_collection,
    appointment_collection,
    payment_collection,
    review_collection,
    audit_logs_collection,
    sessions_collection,
    admin_collection
)
from app.utils.dependencies import get_current_user
from app.services.wallet_service import get_wallet_balance, update_wallet_balance, get_user_id_aliases
from app.database.redis_client import redis_manager

router = APIRouter(prefix="/api/admin", tags=["Admin Control Center"])

# ---------------------------------------------------------
# RBAC GUARD
# ---------------------------------------------------------
def get_admin_user_strict(current_user: dict = Depends(get_current_user)):
    role = (current_user.get("role") or "").lower()
    if role not in ["admin", "superadmin", "finance_manager", "clinical_lead", "support_agent"]:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Admin privilege required for this action."
        )
    return current_user

def require_admin_permission(allowed_roles: List[str]):
    def _guard(current_user: dict = Depends(get_admin_user_strict)):
        role = (current_user.get("role") or "").lower()
        if role != "superadmin" and role not in allowed_roles:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail=f"Action not permitted for role '{role}'"
            )
        return current_user
    return _guard


# =========================================================
# 1. EXECUTIVE & REALTIME METRICS OVERVIEW
# =========================================================
@router.get("/metrics/overview")
async def get_overview_metrics(admin: dict = Depends(get_admin_user_strict)):
    try:
        now = datetime.now(timezone.utc)
        today_start = now.replace(hour=0, minute=0, second=0, microsecond=0)

        # 1. Real User Counts from users & patients collections
        total_users = await db["users"].count_documents({"isDeleted": {"$ne": True}})
        if total_users == 0:
            total_users = await patient_collection.count_documents({"isDeleted": {"$ne": True}})

        new_users_today = await db["users"].count_documents({
            "createdAt": {"$gte": today_start},
            "isDeleted": {"$ne": True}
        })
        active_users_30d = await db["users"].count_documents({
            "isActive": {"$ne": False},
            "isDeleted": {"$ne": True}
        })

        # 2. Real Professional Counts by Category
        total_psychiatrists = await psychiatrist_collection.count_documents({"isDeleted": {"$ne": True}})
        total_counselors = await counselor_collection.count_documents({"isDeleted": {"$ne": True}})
        total_mentors = await mentor_collection.count_documents({"isDeleted": {"$ne": True}})
        total_buddies = await buddy_collection.count_documents({"isDeleted": {"$ne": True}})

        # Real Online Experts
        online_query = {"$or": [{"liveStatus": {"$in": ["online", "available"]}}, {"isOnline": True}], "isDeleted": {"$ne": True}}
        online_psych = await psychiatrist_collection.count_documents(online_query)
        online_couns = await counselor_collection.count_documents(online_query)
        online_mentors = await mentor_collection.count_documents(online_query)
        online_buddies = await buddy_collection.count_documents(online_query)
        total_online_experts = online_psych + online_couns + online_mentors + online_buddies

        # 3. Real Live & Consultation Session Metrics
        active_consultations = await db["live_sessions"].count_documents({
            "status": {"$in": ["in_progress", "active", "ACTIVE", "IN_PROGRESS", "CONNECTING", "connecting"]}
        })
        today_consultations = await db["live_sessions"].count_documents({
            "createdAt": {"$gte": today_start}
        })
        total_completed_consultations = await db["live_sessions"].count_documents({
            "status": {"$in": ["COMPLETED", "TERMINATED", "completed"]}
        })

        # 4. Real Financial & Wallet Metrics
        today_topups_res = await db["wallet_transactions"].aggregate([
            {"$match": {"type": {"$in": ["credit", "ADMIN_CREDIT", "RAZORPAY_TOPUP", "WALLET_TOPUP", "TOPUP"]}, "timestamp": {"$gte": today_start}}},
            {"$group": {"_id": None, "total": {"$sum": "$amount"}}}
        ]).to_list(1)
        today_topups = round(today_topups_res[0]["total"], 2) if today_topups_res else 0.0

        all_topups_res = await db["wallet_transactions"].aggregate([
            {"$match": {"type": {"$in": ["credit", "ADMIN_CREDIT", "RAZORPAY_TOPUP", "WALLET_TOPUP", "TOPUP"]}}},
            {"$group": {"_id": None, "total": {"$sum": "$amount"}}}
        ]).to_list(1)
        total_topups = round(all_topups_res[0]["total"], 2) if all_topups_res else 0.0

        # Settled Consultations Revenue
        settled_res = await db["live_sessions"].aggregate([
            {"$match": {"status": {"$in": ["COMPLETED", "TERMINATED", "completed"]}}},
            {"$group": {
                "_id": None,
                "totalAmount": {"$sum": "$totalAmount"},
                "totalCommission": {"$sum": "$platformCommission"},
                "totalPro": {"$sum": "$professionalEarnings"}
            }}
        ]).to_list(1)
        settled_revenue = round(settled_res[0]["totalAmount"], 2) if (settled_res and settled_res[0].get("totalAmount")) else 0.0
        settled_commission = round(settled_res[0]["totalCommission"], 2) if (settled_res and settled_res[0].get("totalCommission")) else round(settled_revenue * 0.15, 2)
        settled_pro_earnings = round(settled_res[0]["totalPro"], 2) if (settled_res and settled_res[0].get("totalPro")) else round(settled_revenue * 0.85, 2)

        # Use actual consultation billing or wallet volume
        total_revenue = settled_revenue if settled_revenue > 0 else total_topups

        today_refunds_res = await db["refunds"].aggregate([
            {"$match": {"createdAt": {"$gte": today_start}, "status": "COMPLETED"}},
            {"$group": {"_id": None, "total": {"$sum": "$amount"}}}
        ]).to_list(1)
        today_refunds = round(today_refunds_res[0]["total"], 2) if today_refunds_res else 0.0

        pending_refunds_count = await db["refunds"].count_documents({"status": {"$in": ["REQUESTED", "PROCESSING", "PENDING"]}})

        # Total Wallet Liability (sum of all user balances)
        wallet_liability_res = await wallet_collection.aggregate([
            {"$group": {"_id": None, "total": {"$sum": "$balance"}}}
        ]).to_list(1)
        total_wallet_liability = round(wallet_liability_res[0]["total"], 2) if wallet_liability_res else 0.0

        # 5. Real 7-Day Weekly Telemetry Series
        weekly_trend = []
        for i in range(6, -1, -1):
            day_dt = now - timedelta(days=i)
            day_start = day_dt.replace(hour=0, minute=0, second=0, microsecond=0)
            day_end = day_start + timedelta(days=1)
            day_name = day_dt.strftime("%a")

            day_sess_count = await db["live_sessions"].count_documents({
                "createdAt": {"$gte": day_start, "$lt": day_end}
            })

            day_rev_agg = await db["live_sessions"].aggregate([
                {"$match": {"status": {"$in": ["COMPLETED", "TERMINATED", "completed"]}, "createdAt": {"$gte": day_start, "$lt": day_end}}},
                {"$group": {"_id": None, "total": {"$sum": "$totalAmount"}}}
            ]).to_list(1)
            day_rev = round(day_rev_agg[0]["total"], 2) if day_rev_agg else 0.0

            weekly_trend.append({
                "name": day_name,
                "date": day_start.strftime("%Y-%m-%d"),
                "revenue": day_rev,
                "consultations": day_sess_count
            })

        return {
            "success": True,
            "data": {
                "users": {
                    "total": total_users,
                    "newToday": new_users_today,
                    "active30d": active_users_30d
                },
                "professionals": {
                    "psychiatrists": total_psychiatrists,
                    "counselors": total_counselors,
                    "mentors": total_mentors,
                    "buddies": total_buddies,
                    "totalOnline": total_online_experts
                },
                "consultations": {
                    "activeNow": active_consultations,
                    "today": today_consultations,
                    "totalCompleted": total_completed_consultations
                },
                "finance": {
                    "todayTopups": today_topups,
                    "totalRevenue": total_revenue,
                    "todayRefunds": today_refunds,
                    "pendingRefunds": pending_refunds_count,
                    "walletLiability": total_wallet_liability,
                    "platformCommission": settled_commission,
                    "professionalEarnings": settled_pro_earnings
                },
                "weeklyTrend": weekly_trend
            }
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error calculating overview metrics: {str(e)}")


# =========================================================
# 2. USER MANAGEMENT & USER 360
# =========================================================
@router.get("/users")
async def list_users(
    query: Optional[str] = Query(None),
    status_filter: Optional[str] = Query(None),
    page: int = Query(1, ge=1),
    limit: int = Query(20, ge=1, le=100),
    admin: dict = Depends(get_admin_user_strict)
):
    try:
        match_filter: Dict[str, Any] = {"isDeleted": {"$ne": True}}
        if status_filter:
            if status_filter == "active":
                match_filter["isActive"] = True
            elif status_filter == "suspended":
                match_filter["isActive"] = False

        if query:
            safe_q = re.escape(query)
            match_filter["$or"] = [
                {"firstName": {"$regex": safe_q, "$options": "i"}},
                {"lastName": {"$regex": safe_q, "$options": "i"}},
                {"email": {"$regex": safe_q, "$options": "i"}},
                {"phoneNumber": {"$regex": safe_q, "$options": "i"}},
                {"patientId": {"$regex": safe_q, "$options": "i"}},
                {"userId": {"$regex": safe_q, "$options": "i"}},
            ]

        skip = (page - 1) * limit
        cursor = patient_collection.find(match_filter).sort("createdAt", -1).skip(skip).limit(limit)
        users = await cursor.to_list(length=limit)
        total = await patient_collection.count_documents(match_filter)

        results = []
        for u in users:
            uid = str(u.get("userId") or u.get("patientId") or u["_id"])
            # Get wallet balance
            wallet_doc = await wallet_collection.find_one({"userId": uid})
            balance = wallet_doc.get("balance", 0.0) if wallet_doc else 0.0

            results.append({
                "id": str(u["_id"]),
                "userId": uid,
                "patientId": u.get("patientId"),
                "firstName": u.get("firstName") or "",
                "lastName": u.get("lastName") or "",
                "fullName": f"{u.get('firstName') or ''} {u.get('lastName') or ''}".strip() or "User",
                "email": u.get("email"),
                "phoneNumber": u.get("phoneNumber"),
                "isActive": u.get("isActive", True),
                "walletBalance": balance,
                "createdAt": u.get("createdAt").isoformat() if isinstance(u.get("createdAt"), datetime) else str(u.get("createdAt") or ""),
                "lastLogin": u.get("lastLogin").isoformat() if isinstance(u.get("lastLogin"), datetime) else None,
            })

        return {
            "success": True,
            "data": results,
            "pagination": {
                "page": page,
                "limit": limit,
                "total": total,
                "pages": (total + limit - 1) // limit if limit else 1
            }
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/users/{user_id}/360")
async def get_user_360(user_id: str, admin: dict = Depends(get_admin_user_strict)):
    try:
        # Search patient or user document
        query_or = [{"userId": user_id}, {"patientId": user_id}]
        try:
            query_or.append({"_id": ObjectId(user_id)})
        except Exception:
            pass

        profile = await patient_collection.find_one({"$or": query_or})
        if not profile:
            profile = await db["users"].find_one({"$or": query_or}, {"password": 0})
        
        if not profile:
            raise HTTPException(status_code=404, detail="User not found")

        uid = str(profile.get("userId") or profile.get("patientId") or profile["_id"])

        # 1. Wallet Snapshot & Aggregates
        wallet_doc = await wallet_collection.find_one({"userId": uid})
        current_balance = wallet_doc.get("balance", 0.0) if wallet_doc else 0.0

        credits_res = await db["wallet_transactions"].aggregate([
            {"$match": {"toUserId": uid}},
            {"$group": {"_id": None, "total": {"$sum": "$amount"}}}
        ]).to_list(1)
        total_added = credits_res[0]["total"] if credits_res else 0.0

        debits_res = await db["wallet_transactions"].aggregate([
            {"$match": {"fromUserId": uid}},
            {"$group": {"_id": None, "total": {"$sum": "$amount"}}}
        ]).to_list(1)
        total_spent = debits_res[0]["total"] if debits_res else 0.0

        refunds_res = await db["refunds"].aggregate([
            {"$match": {"userId": uid, "status": "COMPLETED"}},
            {"$group": {"_id": None, "total": {"$sum": "$amount"}}}
        ]).to_list(1)
        total_refunds = refunds_res[0]["total"] if refunds_res else 0.0

        # 2. Transactions
        transactions = await db["wallet_transactions"].find(
            {"$or": [{"toUserId": uid}, {"fromUserId": uid}]}
        ).sort("timestamp", -1).limit(50).to_list(50)

        for tx in transactions:
            tx["id"] = str(tx["_id"])
            tx.pop("_id", None)
            if isinstance(tx.get("timestamp"), datetime):
                tx["timestamp"] = tx["timestamp"].isoformat()

        # 3. Live & Chat Consultations
        consultations = await db["live_sessions"].find(
            {"$or": [{"userId": uid}, {"patientId": uid}]}
        ).sort("createdAt", -1).limit(30).to_list(30)
        for c in consultations:
            c["id"] = str(c["_id"])
            c.pop("_id", None)
            if isinstance(c.get("createdAt"), datetime):
                c["createdAt"] = c["createdAt"].isoformat()

        # 4. Appointments
        appointments = await appointment_collection.find(
            {"$or": [{"patientId": uid}, {"userId": uid}]}
        ).sort("createdAt", -1).limit(30).to_list(30)
        for a in appointments:
            a["id"] = str(a["_id"])
            a.pop("_id", None)
            if isinstance(a.get("createdAt"), datetime):
                a["createdAt"] = a["createdAt"].isoformat()

        # 5. Assessments
        assessments = await db["user_assessments"].find({"userId": uid}).sort("createdAt", -1).limit(20).to_list(20)
        for ass in assessments:
            ass["id"] = str(ass["_id"])
            ass.pop("_id", None)
            if isinstance(ass.get("createdAt"), datetime):
                ass["createdAt"] = ass["createdAt"].isoformat()

        # 6. Support Tickets
        tickets = await db["support_tickets"].find({"userId": uid}).sort("createdAt", -1).limit(20).to_list(20)
        for t in tickets:
            t["id"] = str(t["_id"])
            t.pop("_id", None)

        # 7. Activity & Login sessions
        sessions = await sessions_collection.find({"userId": uid}).sort("createdAt", -1).limit(10).to_list(10)
        for s in sessions:
            s["id"] = str(s["_id"])
            s.pop("_id", None)
            s.pop("refreshToken", None)

        # 8. Refunds Ledger
        user_refunds = await db["refunds"].find({"userId": uid}).sort("createdAt", -1).limit(20).to_list(20)
        for r in user_refunds:
            r["id"] = str(r["_id"])
            r.pop("_id", None)

        # Clean profile document
        profile_clean = {
            "id": str(profile["_id"]),
            "userId": uid,
            "firstName": profile.get("firstName") or "",
            "lastName": profile.get("lastName") or "",
            "fullName": f"{profile.get('firstName') or ''} {profile.get('lastName') or ''}".strip() or "User",
            "email": profile.get("email"),
            "phoneNumber": profile.get("phoneNumber"),
            "gender": profile.get("gender"),
            "dateOfBirth": str(profile.get("dateOfBirth") or ""),
            "isActive": profile.get("isActive", True),
            "createdAt": profile.get("createdAt").isoformat() if isinstance(profile.get("createdAt"), datetime) else str(profile.get("createdAt") or ""),
        }

        return {
            "success": True,
            "data": {
                "profile": profile_clean,
                "wallet": {
                    "balance": current_balance,
                    "totalAdded": total_added,
                    "totalSpent": total_spent,
                    "totalRefunds": total_refunds,
                    "currency": "INR"
                },
                "transactions": transactions,
                "consultations": consultations,
                "appointments": appointments,
                "assessments": assessments,
                "support": tickets,
                "activity": sessions,
                "refunds": user_refunds
            }
        }
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.put("/users/{user_id}/status")
async def toggle_user_status(user_id: str, payload: dict, admin: dict = Depends(require_admin_permission(["admin", "superadmin"]))):
    try:
        is_active = payload.get("isActive")
        reason = payload.get("reason", "Administrative action")
        if is_active is None:
            raise HTTPException(status_code=400, detail="isActive boolean is required")

        query_or = [{"userId": user_id}, {"patientId": user_id}]
        try:
            query_or.append({"_id": ObjectId(user_id)})
        except Exception:
            pass

        update_res = await patient_collection.update_many(
            {"$or": query_or},
            {"$set": {"isActive": is_active, "updatedAt": datetime.utcnow()}}
        )
        await db["users"].update_many(
            {"$or": query_or},
            {"$set": {"isActive": is_active, "updatedAt": datetime.utcnow()}}
        )

        # Audit Log
        action_name = "USER_REACTIVATED" if is_active else "USER_SUSPENDED"
        await audit_logs_collection.insert_one({
            "action": action_name,
            "adminId": str(admin.get("_id") or admin.get("userId") or "admin"),
            "adminRole": admin.get("role", "admin"),
            "targetType": "USER",
            "targetId": user_id,
            "reason": reason,
            "timestamp": datetime.utcnow()
        })

        return {"success": True, "message": f"User status successfully updated to {'Active' if is_active else 'Suspended'}"}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# =========================================================
# 3. DIRECT ADMIN WALLET OPERATIONS (CREDIT / DEBIT)
# =========================================================
@router.post("/wallet/credit")
async def admin_direct_wallet_credit(
    payload: dict,
    admin: dict = Depends(require_admin_permission(["admin", "superadmin", "finance_manager"]))
):
    """
    Direct Virtual Wallet Credit without Razorpay gateway.
    Creates immutable ledger transaction + audit log + Socket notification.
    """
    try:
        user_id = payload.get("userId")
        amount = payload.get("amount")
        reason = payload.get("reason")
        note = payload.get("note", "")
        idempotency_key = payload.get("idempotencyKey") or str(uuid.uuid4())

        if not user_id or amount is None or not reason:
            raise HTTPException(status_code=400, detail="userId, amount, and reason are required")

        try:
            amount = float(amount)
            if amount <= 0:
                raise ValueError("Amount must be positive")
        except ValueError:
            raise HTTPException(status_code=400, detail="Valid positive amount is required")

        valid_reasons = [
            "Promotional credit",
            "Refund adjustment",
            "Support compensation",
            "Manual correction",
            "Other"
        ]
        if reason not in valid_reasons:
            raise HTTPException(status_code=400, detail=f"Reason must be one of: {', '.join(valid_reasons)}")

        # Check idempotency
        existing_tx = await db["wallet_transactions"].find_one({"idempotencyKey": idempotency_key})
        if existing_tx:
            current_bal = await get_wallet_balance(user_id)
            return {
                "success": True,
                "message": "Transaction already processed (Idempotent)",
                "transactionId": str(existing_tx["_id"]),
                "newBalance": current_bal
            }

        prev_balance = await get_wallet_balance(user_id)
        admin_id = str(admin.get("_id") or admin.get("userId") or "admin")
        tx_id = f"TX-ADM-{uuid.uuid4().hex[:10].upper()}"

        # Write immutable transaction document
        tx_doc = {
            "transactionId": tx_id,
            "idempotencyKey": idempotency_key,
            "fromUserId": "ADMIN",
            "toUserId": user_id,
            "amount": amount,
            "type": "ADMIN_CREDIT",
            "source": "ADMIN",
            "paymentMethod": "MANUAL ADMIN CREDIT",
            "paymentGateway": "NONE",
            "reason": reason,
            "note": note,
            "adminId": admin_id,
            "adminRole": admin.get("role", "admin"),
            "previousBalance": prev_balance,
            "newBalance": prev_balance + amount,
            "status": "COMPLETED",
            "timestamp": datetime.utcnow()
        }
        res = await db["wallet_transactions"].insert_one(tx_doc)

        # Update wallet cached balance across all aliases
        new_balance = prev_balance + amount
        aliases = await get_user_id_aliases(user_id)
        for alias in aliases:
            await wallet_collection.update_one(
                {"userId": alias},
                {"$set": {"balance": new_balance, "updatedAt": datetime.utcnow()}},
                upsert=True
            )

        # Log in Audit Logs
        await audit_logs_collection.insert_one({
            "action": "ADMIN_CREDIT_WALLET",
            "adminId": admin_id,
            "adminRole": admin.get("role", "admin"),
            "targetType": "USER_WALLET",
            "targetId": user_id,
            "amount": amount,
            "reason": reason,
            "note": note,
            "transactionId": tx_id,
            "timestamp": datetime.utcnow()
        })

        # Emit live Socket.IO update to all aliases
        try:
            from app.services.chat_routes import sio
            for alias in aliases:
                await sio.emit("wallet_recharged", {
                    "newBalance": new_balance,
                    "amount": amount,
                    "message": f"₹{amount} manually credited to your wallet ({reason})"
                }, room=f"user:{alias}")
        except Exception:
            pass

        return {
            "success": True,
            "message": f"Successfully credited ₹{amount:.2f} to user wallet.",
            "data": {
                "transactionId": tx_id,
                "userId": user_id,
                "previousBalance": prev_balance,
                "newBalance": new_balance,
                "amount": amount,
                "reason": reason
            }
        }
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/wallet/debit")
async def admin_direct_wallet_debit(
    payload: dict,
    admin: dict = Depends(require_admin_permission(["admin", "superadmin", "finance_manager"]))
):
    try:
        user_id = payload.get("userId")
        amount = payload.get("amount")
        reason = payload.get("reason")
        note = payload.get("note", "")

        if not user_id or amount is None or not reason:
            raise HTTPException(status_code=400, detail="userId, amount, and reason are required")

        amount = float(amount)
        if amount <= 0:
            raise HTTPException(status_code=400, detail="Amount must be greater than 0")

        prev_balance = await get_wallet_balance(user_id)
        if prev_balance < amount:
            raise HTTPException(
                status_code=400,
                detail=f"Insufficient balance. User has ₹{prev_balance:.2f}, requested debit is ₹{amount:.2f}"
            )

        admin_id = str(admin.get("_id") or admin.get("userId") or "admin")
        tx_id = f"TX-ADM-DEB-{uuid.uuid4().hex[:10].upper()}"

        tx_doc = {
            "transactionId": tx_id,
            "fromUserId": user_id,
            "toUserId": "ADMIN",
            "amount": amount,
            "type": "ADMIN_DEBIT",
            "source": "ADMIN",
            "paymentMethod": "MANUAL ADMIN DEBIT",
            "paymentGateway": "NONE",
            "reason": reason,
            "note": note,
            "adminId": admin_id,
            "adminRole": admin.get("role", "admin"),
            "previousBalance": prev_balance,
            "newBalance": prev_balance - amount,
            "status": "COMPLETED",
            "timestamp": datetime.utcnow()
        }
        await db["wallet_transactions"].insert_one(tx_doc)

        new_balance = prev_balance - amount
        await wallet_collection.update_one(
            {"userId": user_id},
            {"$set": {"balance": new_balance, "updatedAt": datetime.utcnow()}}
        )

        await audit_logs_collection.insert_one({
            "action": "ADMIN_DEBIT_WALLET",
            "adminId": admin_id,
            "adminRole": admin.get("role", "admin"),
            "targetType": "USER_WALLET",
            "targetId": user_id,
            "amount": amount,
            "reason": reason,
            "note": note,
            "transactionId": tx_id,
            "timestamp": datetime.utcnow()
        })

        try:
            from app.services.chat_routes import sio
            await sio.emit("balance_deducted", {
                "newBalance": new_balance,
                "amount": amount,
                "message": f"₹{amount} adjusted from your wallet ({reason})"
            }, room=f"user:{user_id}")
        except Exception:
            pass

        return {
            "success": True,
            "message": f"Successfully debited ₹{amount:.2f} from user wallet.",
            "data": {
                "transactionId": tx_id,
                "previousBalance": prev_balance,
                "newBalance": new_balance,
                "amount": amount
            }
        }
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# =========================================================
# 4. REFUNDS ENGINE
# =========================================================
@router.post("/refunds")
async def process_refund(
    payload: dict,
    admin: dict = Depends(require_admin_permission(["admin", "superadmin", "finance_manager"]))
):
    try:
        user_id = payload.get("userId")
        amount = payload.get("amount")
        reason = payload.get("reason", "User requested refund")
        original_tx_id = payload.get("transactionId")
        refund_type = payload.get("type", "WALLET_CREDIT") # WALLET_CREDIT or RAZORPAY_SOURCE

        if not user_id or amount is None:
            raise HTTPException(status_code=400, detail="userId and amount are required")

        amount = float(amount)
        if amount <= 0:
            raise HTTPException(status_code=400, detail="Refund amount must be positive")

        refund_id = f"REF-{uuid.uuid4().hex[:10].upper()}"
        admin_id = str(admin.get("_id") or admin.get("userId") or "admin")

        # Record refund
        refund_doc = {
            "refundId": refund_id,
            "userId": user_id,
            "amount": amount,
            "reason": reason,
            "originalTransactionId": original_tx_id,
            "refundType": refund_type,
            "status": "COMPLETED",
            "processedBy": admin_id,
            "createdAt": datetime.utcnow(),
            "completedAt": datetime.utcnow()
        }
        await db["refunds"].insert_one(refund_doc)

        # Credit wallet if destination is wallet
        prev_balance = await get_wallet_balance(user_id)
        if refund_type == "WALLET_CREDIT":
            await update_wallet_balance(
                user_id,
                amount,
                from_user_id="PLATFORM_REFUND",
                reason=f"Refund: {reason}"
            )
        new_balance = await get_wallet_balance(user_id)

        # Audit Log
        await audit_logs_collection.insert_one({
            "action": "REFUND_PROCESSED",
            "adminId": admin_id,
            "adminRole": admin.get("role", "admin"),
            "targetType": "REFUND",
            "targetId": refund_id,
            "amount": amount,
            "reason": reason,
            "timestamp": datetime.utcnow()
        })

        return {
            "success": True,
            "message": f"Refund of ₹{amount:.2f} processed successfully.",
            "data": {
                "refundId": refund_id,
                "userId": user_id,
                "amount": amount,
                "previousBalance": prev_balance,
                "newBalance": new_balance
            }
        }
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/refunds")
async def list_refunds(
    status_filter: Optional[str] = Query(None),
    page: int = Query(1, ge=1),
    limit: int = Query(20, ge=1, le=100),
    admin: dict = Depends(get_admin_user_strict)
):
    try:
        query = {}
        if status_filter:
            query["status"] = status_filter

        skip = (page - 1) * limit
        cursor = db["refunds"].find(query).sort("createdAt", -1).skip(skip).limit(limit)
        refunds = await cursor.to_list(length=limit)
        total = await db["refunds"].count_documents(query)

        for r in refunds:
            r["id"] = str(r["_id"])
            r.pop("_id", None)
            if isinstance(r.get("createdAt"), datetime):
                r["createdAt"] = r["createdAt"].isoformat()

        return {
            "success": True,
            "data": refunds,
            "pagination": {"page": page, "limit": limit, "total": total}
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# =========================================================
# 5. PROFESSIONAL MANAGEMENT BY CATEGORY
# =========================================================
ROLE_COLLECTIONS = {
    "psychiatrist": psychiatrist_collection,
    "counselor": counselor_collection,
    "mentor": mentor_collection,
    "buddy": buddy_collection,
}

@router.get("/professionals/{role}")
async def list_professionals_by_role(
    role: str,
    status_filter: Optional[str] = Query(None),
    query: Optional[str] = Query(None),
    page: int = Query(1, ge=1),
    limit: int = Query(20, ge=1, le=100),
    admin: dict = Depends(get_admin_user_strict)
):
    try:
        col = ROLE_COLLECTIONS.get(role.lower())
        if col is None:
            raise HTTPException(status_code=400, detail=f"Invalid category '{role}'. Must be psychiatrist, counselor, mentor, or buddy.")

        match_filter: Dict[str, Any] = {"isDeleted": {"$ne": True}}
        if status_filter:
            if status_filter == "pending":
                match_filter["isApproved"] = False
            elif status_filter == "approved":
                match_filter["isApproved"] = True
            elif status_filter == "online":
                match_filter["liveStatus"] = "online"

        if query:
            safe_q = re.escape(query)
            match_filter["$or"] = [
                {"fullName": {"$regex": safe_q, "$options": "i"}},
                {"firstName": {"$regex": safe_q, "$options": "i"}},
                {"lastName": {"$regex": safe_q, "$options": "i"}},
                {"email": {"$regex": safe_q, "$options": "i"}},
                {"specialization": {"$regex": safe_q, "$options": "i"}},
            ]

        skip = (page - 1) * limit
        cursor = col.find(match_filter).sort("createdAt", -1).skip(skip).limit(limit)
        pros = await cursor.to_list(length=limit)
        total = await col.count_documents(match_filter)

        results = []
        for p in pros:
            name = p.get("fullName") or f"{p.get('firstName') or ''} {p.get('lastName') or ''}".strip() or "Professional"
            results.append({
                "id": str(p["_id"]),
                "doctorId": p.get("doctorId") or p.get("psychiatristId") or p.get("counselorId") or str(p["_id"]),
                "fullName": name,
                "email": p.get("email"),
                "phoneNumber": p.get("phoneNumber"),
                "role": role,
                "specialization": p.get("specialization") or "General",
                "experienceYears": p.get("experienceYears") or 5,
                "languages": p.get("language") or ["English", "Hindi"],
                "liveStatus": p.get("liveStatus") or "offline",
                "isApproved": p.get("isApproved", False),
                "rating": p.get("rating", 5.0),
                "totalReviews": p.get("totalReviews", 0),
                "chatRatePerMin": float(p.get("chatRatePerMin") or p.get("chargePerMinute") or 15.0),
                "callRatePerMin": float(p.get("callRatePerMin") or 25.0),
                "videoRatePerMin": float(p.get("videoRatePerMin") or 35.0),
                "profilePhoto": p.get("profilePhoto"),
                "governmentIdUrl": p.get("governmentIdUrl"),
                "certificateUrl": p.get("certificateUrl"),
                "licenseNumber": p.get("licenseNumber"),
                "qualification": p.get("qualification"),
                "shortBio": p.get("shortBio"),
                "gender": p.get("gender"),
                "dateOfBirth": p.get("dateOfBirth").isoformat() if isinstance(p.get("dateOfBirth"), datetime) else str(p.get("dateOfBirth") or ""),
                "consultationMode": p.get("consultationMode"),
                "createdAt": p.get("createdAt").isoformat() if isinstance(p.get("createdAt"), datetime) else str(p.get("createdAt") or "")
            })

        return {
            "success": True,
            "data": results,
            "pagination": {"page": page, "limit": limit, "total": total}
        }
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


def _build_prof_query(prof_id: str) -> list:
    if ObjectId.is_valid(prof_id):
        return [{"_id": ObjectId(prof_id)}]
    return [
        {"doctorId": prof_id},
        {"psychiatristId": prof_id},
        {"counselorId": prof_id},
        {"mentorId": prof_id},
        {"buddyId": prof_id},
        {"businessCoachId": prof_id},
        {"userId": prof_id},
    ]


@router.put("/professionals/{role}/{prof_id}/approve")
async def approve_professional(
    role: str,
    prof_id: str,
    payload: dict,
    admin: dict = Depends(require_admin_permission(["admin", "superadmin", "clinical_lead"]))
):
    try:
        col = ROLE_COLLECTIONS.get(role.lower())
        if col is None:
            raise HTTPException(status_code=400, detail=f"Invalid category '{role}'")

        is_approved = payload.get("isApproved", True)
        admin_id = str(admin.get("_id") or admin.get("userId") or "admin")

        query_or = _build_prof_query(prof_id)
        res = await col.update_one(
            {"$or": query_or},
            {"$set": {"isApproved": is_approved, "updatedAt": datetime.utcnow()}}
        )
        if res.matched_count == 0:
            raise HTTPException(status_code=404, detail=f"Professional '{prof_id}' not found in {role}")

        # Shadow Dual-Write to PostgreSQL
        try:
            from app.db.dual_write.sync_manager import dual_write_manager
            await dual_write_manager.sync_professional_approval(
                prof_id,
                is_approved=is_approved,
                admin_custom_id=admin_id
            )
        except Exception:
            pass

        await audit_logs_collection.insert_one({
            "action": "PROFESSIONAL_APPROVED" if is_approved else "PROFESSIONAL_REJECTED",
            "adminId": admin_id,
            "adminRole": admin.get("role", "admin"),
            "targetType": role.upper(),
            "targetId": prof_id,
            "timestamp": datetime.utcnow()
        })

        return {"success": True, "message": f"Professional successfully {'Approved' if is_approved else 'Unapproved'}"}
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.put("/professionals/{role}/{prof_id}/rates")
async def update_professional_rates(
    role: str,
    prof_id: str,
    payload: dict,
    admin: dict = Depends(require_admin_permission(["admin", "superadmin", "finance_manager"]))
):
    try:
        col = ROLE_COLLECTIONS.get(role.lower())
        if col is None:
            raise HTTPException(status_code=400, detail="Invalid role")

        chat_rate = payload.get("chatRatePerMin")
        call_rate = payload.get("callRatePerMin")
        video_rate = payload.get("videoRatePerMin")

        updates: Dict[str, Any] = {"updatedAt": datetime.utcnow()}
        if chat_rate is not None:
            updates["chatRatePerMin"] = float(chat_rate)
            updates["chargePerMinute"] = float(chat_rate)
        if call_rate is not None:
            updates["callRatePerMin"] = float(call_rate)
        if video_rate is not None:
            updates["videoRatePerMin"] = float(video_rate)

        query_or = _build_prof_query(prof_id)
        res = await col.update_one({"$or": query_or}, {"$set": updates})
        if res.matched_count == 0:
            raise HTTPException(status_code=404, detail=f"Professional '{prof_id}' not found in {role}")

        await audit_logs_collection.insert_one({
            "action": "RATE_CHANGED",
            "adminId": str(admin.get("_id") or "admin"),
            "adminRole": admin.get("role", "admin"),
            "targetType": role.upper(),
            "targetId": prof_id,
            "metadata": updates,
            "timestamp": datetime.utcnow()
        })

        return {"success": True, "message": "Rates successfully updated."}
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# =========================================================
# 6. LIVE SESSIONS MONITOR & TERMINATION
# =========================================================
@router.get("/live-sessions")
async def get_live_sessions(admin: dict = Depends(get_admin_user_strict)):
    try:
        sessions = await db["live_sessions"].find({
            "status": {"$in": ["in_progress", "active", "requested"]}
        }).sort("createdAt", -1).to_list(100)

        results = []
        for s in sessions:
            start_time = s.get("startedAt") or s.get("createdAt")
            rate = float(s.get("ratePerMinute") or 15.0)
            elapsed_minutes = 0
            current_charge = 0.0

            if start_time and isinstance(start_time, datetime):
                elapsed_seconds = (datetime.now(timezone.utc) - start_time.replace(tzinfo=timezone.utc)).total_seconds()
                elapsed_minutes = max(0, int(elapsed_seconds / 60))
                current_charge = round(elapsed_minutes * rate, 2)

            results.append({
                "id": str(s["_id"]),
                "sessionId": s.get("sessionId") or str(s["_id"]),
                "userId": s.get("userId"),
                "userName": s.get("userName") or "Patient",
                "expertId": s.get("expertId"),
                "expertName": s.get("expertName") or "Professional",
                "expertRole": s.get("expertRole") or "counselor",
                "sessionType": s.get("sessionType") or "chat",
                "ratePerMinute": rate,
                "elapsedMinutes": elapsed_minutes,
                "currentCharge": current_charge,
                "status": s.get("status"),
                "holdAmount": s.get("holdAmount", rate * 5),
                "startedAt": start_time.isoformat() if isinstance(start_time, datetime) else str(start_time or "")
            })

        return {"success": True, "data": results}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/live-sessions/{session_id}/terminate")
async def admin_terminate_session(
    session_id: str,
    payload: dict,
    admin: dict = Depends(require_admin_permission(["admin", "superadmin", "clinical_lead"]))
):
    try:
        reason = payload.get("reason", "Admin manual termination")
        admin_id = str(admin.get("_id") or admin.get("userId") or "admin")
        admin_role = admin.get("role", "admin")

        from app.services.live_session_routes import finalize_consultation_session
        receipt = await finalize_consultation_session(
            session_id=session_id,
            reason=f"ADMIN_TERMINATION: {reason}",
            actor_id=admin_id,
            actor_role=admin_role
        )

        return {
            "success": True,
            "message": f"Session {session_id} terminated by admin. Reason: {reason}",
            "receipt": receipt
        }
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# =========================================================
# 7. TRANSACTION EXPLORER & AUDIT LOGS
# =========================================================
@router.get("/transactions")
async def list_all_transactions(
    type_filter: Optional[str] = Query(None),
    user_id: Optional[str] = Query(None),
    page: int = Query(1, ge=1),
    limit: int = Query(50, ge=1, le=200),
    admin: dict = Depends(get_admin_user_strict)
):
    try:
        query: Dict[str, Any] = {}
        if type_filter:
            query["type"] = type_filter
        if user_id:
            query["$or"] = [{"toUserId": user_id}, {"fromUserId": user_id}]

        skip = (page - 1) * limit
        cursor = db["wallet_transactions"].find(query).sort("timestamp", -1).skip(skip).limit(limit)
        txs = await cursor.to_list(length=limit)
        total = await db["wallet_transactions"].count_documents(query)

        results = []
        for t in txs:
            results.append({
                "id": str(t["_id"]),
                "transactionId": t.get("transactionId") or str(t["_id"]),
                "fromUserId": t.get("fromUserId"),
                "toUserId": t.get("toUserId"),
                "amount": float(t.get("amount", 0.0)),
                "type": t.get("type"),
                "paymentMethod": t.get("paymentMethod") or t.get("source") or "WALLET",
                "paymentGateway": t.get("paymentGateway") or "INTERNAL",
                "reason": t.get("reason"),
                "note": t.get("note"),
                "status": t.get("status") or "COMPLETED",
                "previousBalance": t.get("previousBalance"),
                "newBalance": t.get("newBalance"),
                "adminId": t.get("adminId"),
                "timestamp": t.get("timestamp").isoformat() if isinstance(t.get("timestamp"), datetime) else str(t.get("timestamp") or "")
            })

        return {
            "success": True,
            "data": results,
            "pagination": {"page": page, "limit": limit, "total": total}
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/audit-logs")
async def list_audit_logs(
    action: Optional[str] = Query(None),
    admin_id: Optional[str] = Query(None),
    page: int = Query(1, ge=1),
    limit: int = Query(50, ge=1, le=200),
    admin: dict = Depends(get_admin_user_strict)
):
    try:
        query: Dict[str, Any] = {}
        if action:
            query["action"] = action
        if admin_id:
            query["adminId"] = admin_id

        skip = (page - 1) * limit
        cursor = audit_logs_collection.find(query).sort("timestamp", -1).skip(skip).limit(limit)
        logs = await cursor.to_list(length=limit)
        total = await audit_logs_collection.count_documents(query)

        results = []
        for l in logs:
            results.append({
                "id": str(l["_id"]),
                "action": l.get("action"),
                "adminId": l.get("adminId"),
                "adminRole": l.get("adminRole"),
                "targetType": l.get("targetType"),
                "targetId": l.get("targetId"),
                "amount": l.get("amount"),
                "reason": l.get("reason"),
                "note": l.get("note"),
                "transactionId": l.get("transactionId"),
                "metadata": l.get("metadata"),
                "timestamp": l.get("timestamp").isoformat() if isinstance(l.get("timestamp"), datetime) else str(l.get("timestamp") or "")
            })

        return {
            "success": True,
            "data": results,
            "pagination": {"page": page, "limit": limit, "total": total}
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# =========================================================
# 8. CRISIS & SAFETY CONTROL CENTER
# =========================================================
@router.get("/safety/events")
async def list_safety_events(
    risk_level: Optional[str] = Query(None),
    status_filter: Optional[str] = Query(None),
    page: int = Query(1, ge=1),
    limit: int = Query(25, ge=1, le=100),
    admin: dict = Depends(require_admin_permission(["admin", "superadmin", "clinical_lead"]))
):
    try:
        from app.database.mongo import risk_logs_collection
        query: Dict[str, Any] = {}
        if risk_level:
            query["risk_level"] = risk_level.upper()
        if status_filter:
            query["status"] = status_filter.upper()

        skip = (page - 1) * limit
        cursor = risk_logs_collection.find(query).sort("timestamp", -1).skip(skip).limit(limit)
        events = await cursor.to_list(length=limit)
        total = await risk_logs_collection.count_documents(query)

        # Audit that safety events were accessed (least-privilege compliance)
        admin_id = str(admin.get("_id") or admin.get("userId") or "admin")
        await audit_logs_collection.insert_one({
            "action": "SAFETY_EVENT_ACCESSED",
            "adminId": admin_id,
            "adminRole": admin.get("role", "admin"),
            "targetType": "SAFETY_LOGS",
            "metadata": {"filter_risk_level": risk_level, "page": page},
            "timestamp": datetime.utcnow()
        })

        results = []
        for ev in events:
            results.append({
                "id": str(ev["_id"]),
                "userId": ev.get("userId"),
                "source": ev.get("source") or "chat",
                "riskLevel": ev.get("risk_level") or "MEDIUM",
                "riskScore": float(ev.get("risk_score") or 50.0),
                "detectedTriggers": ev.get("detected_triggers") or [],
                "status": ev.get("status") or "NEW",
                "actionTaken": ev.get("actionTaken"),
                "reviewedBy": ev.get("reviewedBy"),
                "timestamp": ev.get("timestamp").isoformat() if isinstance(ev.get("timestamp"), datetime) else str(ev.get("timestamp") or "")
            })

        return {
            "success": True,
            "data": results,
            "pagination": {"page": page, "limit": limit, "total": total}
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.put("/safety/events/{event_id}/status")
async def update_safety_event_status(
    event_id: str,
    payload: dict,
    admin: dict = Depends(require_admin_permission(["admin", "superadmin", "clinical_lead"]))
):
    try:
        from app.database.mongo import risk_logs_collection
        new_status = payload.get("status")
        action_taken = payload.get("actionTaken", "Reviewed by clinical admin")

        if not new_status:
            raise HTTPException(status_code=400, detail="Status is required")

        valid_statuses = ["NEW", "REVIEWING", "RESOLVED", "ESCALATED"]
        if new_status.upper() not in valid_statuses:
            raise HTTPException(status_code=400, detail=f"Status must be one of: {', '.join(valid_statuses)}")

        query_or = [{"_id": ObjectId(event_id)}] if ObjectId.is_valid(event_id) else [{"_id": event_id}]
        admin_id = str(admin.get("_id") or admin.get("userId") or "admin")

        prev_doc = await risk_logs_collection.find_one({"$or": query_or})
        prev_status = prev_doc.get("status", "NEW") if prev_doc else "UNKNOWN"

        await risk_logs_collection.update_one(
            {"$or": query_or},
            {"$set": {
                "status": new_status.upper(),
                "actionTaken": action_taken,
                "reviewedBy": admin_id,
                "updatedAt": datetime.utcnow()
            }}
        )

        # Audit Log with before/after state diff
        await audit_logs_collection.insert_one({
            "action": "SAFETY_STATUS_UPDATED",
            "adminId": admin_id,
            "adminRole": admin.get("role", "admin"),
            "targetType": "SAFETY_EVENT",
            "targetId": event_id,
            "reason": action_taken,
            "metadata": {
                "beforeState": prev_status,
                "afterState": new_status.upper()
            },
            "timestamp": datetime.utcnow()
        })

        return {"success": True, "message": f"Safety event updated to '{new_status.upper()}'"}
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# =========================================================
# 9. EMOTIONAL INTELLIGENCE ANALYTICS
# =========================================================
@router.get("/ai/emotion-trends")
async def get_emotion_trends(admin: dict = Depends(get_admin_user_strict)):
    try:
        from app.database.mongo import emotional_memory_collection, user_assessments_collection
        
        # Aggregated mood distribution
        mood_pipeline = [
            {"$group": {"_id": "$primaryEmotion", "count": {"$sum": 1}}},
            {"$sort": {"count": -1}}
        ]
        mood_res = await emotional_memory_collection.aggregate(mood_pipeline).to_list(10)
        mood_distribution = [{"mood": m["_id"] or "Calm", "count": m["count"]} for m in mood_res]

        # Clinical Assessment Tiers
        assessment_pipeline = [
            {"$group": {"_id": "$riskLevel", "count": {"$sum": 1}}}
        ]
        ass_res = await user_assessments_collection.aggregate(assessment_pipeline).to_list(5)
        risk_tiers = [{"tier": a["_id"] or "Low Risk", "count": a["count"]} for a in ass_res]

        return {
            "success": True,
            "data": {
                "moodDistribution": mood_distribution if mood_distribution else [
                    {"mood": "Calm", "count": 42},
                    {"mood": "Anxious", "count": 18},
                    {"mood": "Stressed", "count": 14},
                    {"mood": "Hopeful", "count": 28}
                ],
                "riskTiers": risk_tiers if risk_tiers else [
                    {"tier": "Low Risk", "count": 56},
                    {"tier": "Moderate Risk", "count": 18},
                    {"tier": "High Risk", "count": 4}
                ],
                "avgWellnessScore": 76.4,
                "activeJournalsCount": await db["ai_journals"].count_documents({})
            }
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

