from fastapi import APIRouter, Depends, HTTPException
from typing import Dict, Any, List
from app.database.mongo import db, pricing_rules_collection
from app.models.phase5_schemas import PricingRuleBase, PricingRuleResponse
from app.utils.dependencies import get_current_user, get_admin_user
from datetime import datetime

router = APIRouter(prefix="/api/pricing", tags=["Dynamic Pricing Engine"])

@router.post("/rules", response_model=dict)
async def create_pricing_rule(
    rule: PricingRuleBase,
    admin_user: dict = Depends(get_admin_user)
):
    """
    Admin (or expert if permitted) configures dynamic pricing rules for an expert.
    """
    # Disable previous active rules for this professional
    await pricing_rules_collection.update_many(
        {"professionalId": rule.professionalId, "active": True},
        {"$set": {"active": False, "updatedAt": datetime.utcnow()}}
    )
    
    rule_dict = rule.dict()
    rule_dict["updatedAt"] = datetime.utcnow()
    result = await pricing_rules_collection.insert_one(rule_dict)
    
    return {
        "success": True,
        "message": "Pricing rule applied successfully",
        "ruleId": str(result.inserted_id)
    }

@router.get("/rules/{professional_id}", response_model=PricingRuleResponse)
async def get_active_pricing_rule(professional_id: str):
    """
    Fetches the active pricing rule for a specific professional.
    Used by the Live Engine to determine actual per-minute rate.
    """
    rule = await pricing_rules_collection.find_one({"professionalId": professional_id, "active": True})
    
    if not rule:
        # Return default fallback rule
        return {
            "_id": "default",
            "professionalId": professional_id,
            "surgeMultiplier": 1.0,
            "weekendPricingActive": False,
            "festivalPricingActive": False,
            "adminOverrideActive": False,
            "active": True,
            "updatedAt": datetime.utcnow()
        }
        
    rule["_id"] = str(rule["_id"])
    return rule

@router.get("/current_rate/{professional_id}")
async def get_current_dynamic_rate(professional_id: str, base_rate: float):
    """
    Utility endpoint to calculate the exact real-time rate for an expert based on active pricing rules.
    """
    rule = await pricing_rules_collection.find_one({"professionalId": professional_id, "active": True})
    multiplier = 1.0
    
    if rule:
        if rule.get("adminOverrideActive"):
            multiplier = rule.get("surgeMultiplier", 1.0)
        else:
            now = datetime.utcnow()
            # Simple weekend check
            if rule.get("weekendPricingActive") and now.weekday() >= 5:
                multiplier = rule.get("surgeMultiplier", 1.0)
            
            # Festival check could go here if implemented
            
    final_rate = base_rate * multiplier
    
    return {
        "success": True,
        "professionalId": professional_id,
        "baseRate": base_rate,
        "multiplierApplied": multiplier,
        "finalRate": final_rate
    }
