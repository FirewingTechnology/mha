from fastapi import APIRouter, Depends, HTTPException
from typing import Dict, Any, List
from datetime import datetime, timedelta, timezone
from bson import ObjectId
from app.database.mongo import db
from app.utils.dependencies import get_current_user
from app.services.wallet_service import get_wallet_balance, get_user_id_aliases

router = APIRouter(prefix="/api/expert/analytics", tags=["Professional Analytics Dashboard"])

@router.get("/dashboard")
async def get_expert_dashboard_stats(current_user: dict = Depends(get_current_user)):
    """
    Authoritative Analytics for the Professional Dashboard & Earnings Screen.
    - Real-time revenue derived from immutable ledger records & expert_earnings
    - Aliases-resolved across MongoDB _id and custom role IDs
    - Last 6-month monthly trend
    - Real recent transaction records
    """
    role = (current_user.get("role") or "").lower()
    if role not in ["psychiatrist", "counselor", "buddy", "business_coach", "mentor", "doctor", "admin"]:
        raise HTTPException(status_code=403, detail="Only professionals can view these analytics")
        
    professional_id = current_user.get("userId") or str(current_user.get("_id"))
    aliases = await get_user_id_aliases(professional_id)
    if professional_id not in aliases:
        aliases.append(professional_id)

    now = datetime.now(timezone.utc)
    today_start = now.replace(hour=0, minute=0, second=0, microsecond=0)
    week_start = today_start - timedelta(days=now.weekday())
    month_start = today_start.replace(day=1)
    year_start = today_start.replace(month=1, day=1)

    # 1. Fetch all earnings from expert_earnings collection
    earnings_cursor = db["expert_earnings"].find({"expertId": {"$in": aliases}}).sort("createdAt", -1)
    all_earnings = await earnings_cursor.to_list(length=2000)

    # If empty, also fallback to querying wallet_transactions for professional earnings
    wallet_tx_earnings = []
    if not all_earnings:
        tx_cursor = db["wallet_transactions"].find({
            "toUserId": {"$in": aliases},
            "type": {"$in": ["credit", "PROFESSIONAL_EARNING", "CONSULTATION_EARNING"]}
        }).sort("timestamp", -1)
        wallet_tx_earnings = await tx_cursor.to_list(length=2000)

    today_rev = 0.0
    week_rev = 0.0
    month_rev = 0.0
    year_rev = 0.0
    lifetime_rev = 0.0
    today_sessions = 0

    # Monthly breakdown for the last 6 months
    month_buckets = {}
    for i in range(5, -1, -1):
        # Calculate year and month
        y = now.year
        m = now.month - i
        while m <= 0:
            m += 12
            y -= 1
        m_label = datetime(y, m, 1).strftime("%b")
        month_buckets[f"{y}-{m:02d}"] = {"label": m_label, "amount": 0.0, "sessions": 0}

    if all_earnings:
        for e in all_earnings:
            amt = float(e.get("professionalAmount") or e.get("amount") or 0.0)
            c_at = e.get("createdAt") or now
            if isinstance(c_at, str):
                try:
                    c_at = datetime.fromisoformat(c_at.replace("Z", "+00:00"))
                except Exception:
                    c_at = now
            if c_at.tzinfo is None:
                c_at = c_at.replace(tzinfo=timezone.utc)

            lifetime_rev += amt
            if c_at >= year_start:
                year_rev += amt
            if c_at >= month_start:
                month_rev += amt
            if c_at >= week_start:
                week_rev += amt
            if c_at >= today_start:
                today_rev += amt
                today_sessions += 1

            bucket_key = f"{c_at.year}-{c_at.month:02d}"
            if bucket_key in month_buckets:
                month_buckets[bucket_key]["amount"] += amt
                month_buckets[bucket_key]["sessions"] += 1
    else:
        for tx in wallet_tx_earnings:
            amt = float(tx.get("amount", 0.0))
            t_at = tx.get("timestamp") or now
            if isinstance(t_at, str):
                try:
                    t_at = datetime.fromisoformat(t_at.replace("Z", "+00:00"))
                except Exception:
                    t_at = now
            if t_at.tzinfo is None:
                t_at = t_at.replace(tzinfo=timezone.utc)

            lifetime_rev += amt
            if t_at >= year_start:
                year_rev += amt
            if t_at >= month_start:
                month_rev += amt
            if t_at >= week_start:
                week_rev += amt
            if t_at >= today_start:
                today_rev += amt
                today_sessions += 1

            bucket_key = f"{t_at.year}-{t_at.month:02d}"
            if bucket_key in month_buckets:
                month_buckets[bucket_key]["amount"] += amt
                month_buckets[bucket_key]["sessions"] += 1

    # Format monthly trend
    monthly_trend = [
        {"month": v["label"], "amount": round(v["amount"], 2), "sessions": v["sessions"]}
        for v in month_buckets.values()
    ]

    # Total completed sessions count
    completed_sessions_count = await db["live_sessions"].count_documents({
        "$or": [
            {"expertId": {"$in": aliases}},
            {"professionalId": {"$in": aliases}}
        ],
        "status": {"$in": ["COMPLETED", "completed", "TERMINATED", "terminated", "ended", "ENDED"]}
    })
    total_sessions_count = max(len(all_earnings), completed_sessions_count)

    # 2. Real wallet balance from authoritative ledger
    wallet_balance = await get_wallet_balance(professional_id)

    # 3. Recent Real Transactions
    recent_transactions = []
    tx_cursor = db["wallet_transactions"].find({
        "$or": [
            {"toUserId": {"$in": aliases}},
            {"fromUserId": {"$in": aliases}}
        ]
    }).sort("timestamp", -1).limit(20)

    async for tx in tx_cursor:
        is_credit = tx.get("toUserId") in aliases
        amt = float(tx.get("amount", 0.0))
        t_at = tx.get("timestamp") or now
        t_str = t_at.strftime("%d %b, %I:%M %p") if isinstance(t_at, datetime) else str(t_at)
        
        reason = tx.get("reason") or ("Consultation Earning" if is_credit else "Payout / Withdrawal")
        client_name = tx.get("clientName") or tx.get("fromUserName") or "Client"
        
        # Calculate initials
        words = client_name.strip().split()
        initials = (words[0][0] + (words[1][0] if len(words) > 1 else "")) if words else "CL"

        recent_transactions.append({
            "id": str(tx.get("_id")),
            "transactionId": str(tx.get("_id")),
            "clientName": client_name,
            "initials": initials.upper(),
            "type": "Credit" if is_credit else "Debit",
            "reason": reason,
            "amount": round(amt, 2),
            "date": t_str,
            "timestamp": t_at.isoformat() if isinstance(t_at, datetime) else str(t_at)
        })

    avg_per_session = round(lifetime_rev / total_sessions_count, 2) if total_sessions_count > 0 else 0.0

    return {
        "success": True,
        "analytics": {
            "revenue": {
                "today": round(today_rev, 2),
                "weekly": round(week_rev, 2),
                "monthly": round(month_rev, 2),
                "yearly": round(year_rev, 2),
                "lifetime": round(lifetime_rev, 2),
            },
            "sessions": {
                "totalSessions": total_sessions_count,
                "todaySessions": today_sessions,
                "avgPerSession": avg_per_session,
            },
            "availableWalletBalance": round(wallet_balance, 2),
            "monthlyTrend": monthly_trend,
            "recentTransactions": recent_transactions
        }
    }
