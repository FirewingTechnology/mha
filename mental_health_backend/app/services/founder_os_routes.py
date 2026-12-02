from fastapi import APIRouter, Depends, HTTPException
from typing import Dict, Any
from app.database.mongo import db, data_snapshots_collection
from app.utils.dependencies import get_current_user

router = APIRouter(prefix="/api/founder-os", tags=["Founder Command Center"])

@router.get("/metrics")
async def get_global_metrics(current_user: dict = Depends(get_current_user)):
    """
    Super Admin (Founder) Dashboard that aggregates data globally across ALL tenants.
    """
    if current_user.get("role") not in ["admin", "super_admin"]:
        raise HTTPException(status_code=403, detail="Admin or Super Admin access required for Founder OS")
        
    # 1. Total Tenants
    total_tenants = await db["organizations"].count_documents({"isActive": True})
    
    # 2. Global MRR Estimate (Aggregating all completed live sessions across all tenants)
    mrr_pipeline = [
        {"$match": {"status": "completed"}}, 
        {"$group": {"_id": None, "totalRevenue": {"$sum": "$expertEarnings"}}} # Using mock field
    ]
    cursor = db["live_sessions"].aggregate(mrr_pipeline)
    mrr_result = await cursor.to_list(length=1)
    global_mrr = mrr_result[0].get("totalRevenue", 0.0) if mrr_result else 0.0
    
    # 3. Top Tenants by user count
    tenant_pipeline = [
        {"$group": {"_id": "$tenantId", "totalUsers": {"$sum": 1}}},
        {"$sort": {"totalUsers": -1}},
        {"$limit": 5}
    ]
    top_tenants_cursor = db["users"].aggregate(tenant_pipeline)
    top_tenants = await top_tenants_cursor.to_list(length=5)
    
    # Clean ObjectIds
    for doc in top_tenants:
        doc["_id"] = str(doc.get("_id") or "Global Marketplace")
    
    return {
        "success": True,
        "metrics": {
            "totalActiveTenants": total_tenants,
            "globalMRR": global_mrr,
            "topTenants": top_tenants,
            "runwayMonths": "24", # Mocked for dashboard
            "burnRate": "$15,000/mo" # Mocked for dashboard
        }
    }
