from fastapi import APIRouter, Depends, HTTPException, BackgroundTasks
from datetime import datetime, timezone
from app.database.mongo import db, daily_metrics, payment_collection, appointment_collection, patient_collection
from app.utils.dependencies import get_current_user

router = APIRouter(prefix="/api/admin/warehouse", tags=["Data Warehouse"])

def get_admin(current_user: dict = Depends(get_current_user)):
    if current_user.get("role") not in ["admin", "super_admin"]:
        raise HTTPException(status_code=403, detail="Super Admin required")
    return current_user

async def sync_warehouse_job():
    # Example logic to roll up today's data and store it in `daily_metrics`
    now = datetime.now(timezone.utc)
    today = now.replace(hour=0, minute=0, second=0, microsecond=0)
    
    total_rev_res = await payment_collection.aggregate([
        {"$match": {"status": "captured", "created_at": {"$gte": today}}}, 
        {"$group": {"_id": None, "total": {"$sum": "$amount_inr"}}}
    ]).to_list(1)
    revenue = total_rev_res[0]["total"] if total_rev_res else 0

    appointments = await appointment_collection.count_documents({"createdAt": {"$gte": today}})
    patients = await patient_collection.count_documents({"createdAt": {"$gte": today}})

    await daily_metrics.update_one(
        {"date": today},
        {"$set": {"revenue": revenue, "appointments": appointments, "newPatients": patients, "updatedAt": now}},
        upsert=True
    )
    print(f"Data warehouse synced for {today}")

@router.post("/sync")
async def manual_sync_warehouse(background_tasks: BackgroundTasks, admin: dict = Depends(get_admin)):
    """
    Manually trigger the data warehouse ETL pipeline. In prod, this is a CRON job.
    """
    try:
        background_tasks.add_task(sync_warehouse_job)
        return {"success": True, "message": "Warehouse sync job queued."}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
