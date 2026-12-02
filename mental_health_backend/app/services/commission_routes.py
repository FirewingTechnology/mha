from fastapi import APIRouter, Depends, HTTPException, Query
from typing import List
from datetime import datetime
from bson import ObjectId
from app.database.mongo import db, commission_rules_collection
from app.models.phase5_schemas import CommissionRuleBase, CommissionRuleResponse
from app.utils.dependencies import get_admin_user

router = APIRouter(prefix="/api/commissions", tags=["Commission Engine"])

@router.post("/rules", response_model=dict)
async def create_commission_rule(
    rule: CommissionRuleBase,
    admin_user: dict = Depends(get_admin_user)
):
    """
    Admin creates a new commission rule (e.g., 20% platform fee for Psychiatrists).
    """
    rule_dict = rule.dict()
    rule_dict["createdAt"] = datetime.utcnow()
    
    result = await commission_rules_collection.insert_one(rule_dict)
    
    return {
        "success": True,
        "message": "Commission rule created successfully",
        "ruleId": str(result.inserted_id)
    }

@router.get("/rules", response_model=List[CommissionRuleResponse])
async def get_commission_rules(
    admin_user: dict = Depends(get_admin_user),
    active_only: bool = Query(True)
):
    """
    Admin fetches all commission rules.
    """
    query = {"isActive": True} if active_only else {}
    cursor = commission_rules_collection.find(query).sort("createdAt", -1)
    rules = await cursor.to_list(length=100)
    
    for rule in rules:
        rule["_id"] = str(rule["_id"])
        
    return rules

@router.put("/rules/{rule_id}/toggle")
async def toggle_commission_rule(
    rule_id: str,
    admin_user: dict = Depends(get_admin_user)
):
    """
    Enable or disable a specific commission rule.
    """
    try:
        obj_id = ObjectId(rule_id)
    except:
        raise HTTPException(status_code=400, detail="Invalid rule ID")
        
    rule = await commission_rules_collection.find_one({"_id": obj_id})
    if not rule:
        raise HTTPException(status_code=404, detail="Rule not found")
        
    new_status = not rule.get("isActive", True)
    await commission_rules_collection.update_one(
        {"_id": obj_id},
        {"$set": {"isActive": new_status}}
    )
    
    return {"success": True, "message": f"Rule is now {'Active' if new_status else 'Inactive'}"}

# Internal utility function to calculate net expert amount based on active rules
async def calculate_expert_net_amount(amount: float, role: str) -> dict:
    """
    Utility for the Live Session engine to calculate the actual amount the expert receives.
    It checks active rules and deducts platform fee, TDS, GST.
    """
    # Find the most specific active rule for this role, fallback to global
    rule = await commission_rules_collection.find_one({
        "isActive": True,
        "$or": [{"targetRole": role}, {"targetRole": None}]
    }, sort=[("targetRole", -1)]) # Prioritize role-specific rules over global
    
    if not rule:
        # Default fallback if no rules configured: 100% to expert (for safe backwards compatibility)
        return {
            "gross": amount,
            "platformFee": 0.0,
            "tds": 0.0,
            "gst": 0.0,
            "net": amount
        }
        
    platform_fee = amount * (rule.get("platformCommissionPercent", 0) / 100)
    tds = amount * (rule.get("tdsPercent", 0) / 100)
    gst = platform_fee * (rule.get("gstPercent", 0) / 100) # GST usually applies on the platform fee
    
    net = amount - platform_fee - tds
    
    return {
        "gross": amount,
        "platformFee": platform_fee,
        "tds": tds,
        "gst": gst,
        "net": net,
        "ruleApplied": str(rule["_id"])
    }
