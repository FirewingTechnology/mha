from fastapi import APIRouter, Depends, HTTPException
from typing import Dict, Any, List
from datetime import datetime, timedelta
from app.database.mongo import db
from app.utils.dependencies import get_admin_user

router = APIRouter(prefix="/api/ceo", tags=["CEO Dashboard"])

@router.get("/metrics/overview")
async def get_ceo_metrics_overview(admin_user: dict = Depends(get_admin_user)):
    """
    Returns real-time CEO level metrics utilizing MongoDB Aggregations.
    Gross Revenue, Net Revenue, Commission Earned, Wallet Liability.
    """
    # Verify super-admin/CEO role here if needed
    
    # 1. Total Wallet Liability (sum of all user balances)
    wallet_pipeline = [
        {"$group": {"_id": None, "totalLiability": {"$sum": "$balance"}}}
    ]
    liability_cursor = db["wallet"].aggregate(wallet_pipeline)
    liability_result = await liability_cursor.to_list(length=1)
    total_liability = liability_result[0]["totalLiability"] if liability_result else 0.0

    # 2. Today's Revenue & Gross Revenue
    today = datetime.utcnow().replace(hour=0, minute=0, second=0, microsecond=0)
    
    tx_pipeline = [
        {"$match": {"type": "credit", "reason": {"$regex": "recharge|add", "$options": "i"}}},
        {"$facet": {
            "today": [
                {"$match": {"timestamp": {"$gte": today}}},
                {"$group": {"_id": None, "revenue": {"$sum": "$amount"}}}
            ],
            "total": [
                {"$group": {"_id": None, "revenue": {"$sum": "$amount"}}}
            ]
        }}
    ]
    tx_cursor = db["wallet_transactions"].aggregate(tx_pipeline)
    tx_result = await tx_cursor.to_list(length=1)
    
    today_revenue = 0.0
    gross_revenue = 0.0
    if tx_result:
        today_data = tx_result[0].get("today", [])
        total_data = tx_result[0].get("total", [])
        if today_data: today_revenue = today_data[0].get("revenue", 0.0)
        if total_data: gross_revenue = total_data[0].get("revenue", 0.0)

    # 3. Pending Settlements
    settlement_pipeline = [
        {"$match": {"status": "pending"}},
        {"$group": {"_id": None, "totalPending": {"$sum": "$amount"}}}
    ]
    st_cursor = db["settlements"].aggregate(settlement_pipeline)
    st_result = await st_cursor.to_list(length=1)
    pending_settlements = st_result[0]["totalPending"] if st_result else 0.0

    return {
        "success": True,
        "metrics": {
            "todaysRevenue": today_revenue,
            "grossRevenue": gross_revenue,
            "walletLiability": total_liability,
            "pendingSettlements": pending_settlements,
            "mrr": gross_revenue * 0.15, # Placeholder MRR estimate based on commissions
            "burnRate": 15000.0, # Placeholder fixed cost
            "activeLiveSessions": await db["live_sessions"].count_documents({"status": "active"}),
            "totalUsers": await db["users"].count_documents({}),
            "totalExperts": await db["psychiatrists"].count_documents({}) + await db["counselors"].count_documents({})
        }
    }

@router.get("/metrics/top_categories")
async def get_top_categories(admin_user: dict = Depends(get_admin_user)):
    """
    Returns the most active/profitable categories.
    """
    # Simple count of completed sessions by role
    pipeline = [
        {"$match": {"status": "completed"}},
        {"$group": {"_id": "$professionalRole", "totalSessions": {"$sum": 1}, "totalMinutes": {"$sum": "$duration"}}},
        {"$sort": {"totalSessions": -1}}
    ]
    cursor = db["live_sessions"].aggregate(pipeline)
    results = await cursor.to_list(length=10)
    
    return {"success": True, "categories": results}
