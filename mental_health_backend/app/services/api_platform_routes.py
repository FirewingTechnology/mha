from fastapi import APIRouter, Depends, HTTPException
from typing import List
import hashlib
import secrets
from app.database.mongo import db, api_keys_collection, webhooks_collection
from app.models.phase7_schemas import APIKeyBase, WebhookBase
from app.utils.dependencies import get_admin_user
from app.utils.tenant_middleware import get_tenant_filter

router = APIRouter(prefix="/api/platform", tags=["API & Webhooks Engine"])

@router.post("/keys")
async def generate_api_key(
    name: str,
    admin_user: dict = Depends(get_admin_user)
):
    """
    Generates a developer API Key for the active Tenant to integrate with custom frontends.
    """
    t_filter = get_tenant_filter()
    tenant_id = t_filter.get("tenantId")
    if not tenant_id:
        raise HTTPException(status_code=400, detail="Must be scoped to a Tenant Organization to generate API keys")

    # Generate raw key
    raw_key = f"nvra_{secrets.token_urlsafe(32)}"
    
    # Hash it for storage
    key_hash = hashlib.sha256(raw_key.encode()).hexdigest()
    
    key_doc = APIKeyBase(
        tenantId=tenant_id,
        name=name,
        keyHash=key_hash,
        scopes=["read", "write"]
    )
    
    await api_keys_collection.insert_one(key_doc.dict())
    
    # Return raw key ONLY ONCE
    return {
        "success": True,
        "message": "Store this API key securely. It will not be shown again.",
        "apiKey": raw_key
    }

@router.post("/webhooks", response_model=dict)
async def register_webhook(
    webhook: WebhookBase,
    admin_user: dict = Depends(get_admin_user)
):
    """
    Registers a Webhook URL to receive live event updates (e.g. Session Ended).
    """
    t_filter = get_tenant_filter()
    tenant_id = t_filter.get("tenantId")
    if not tenant_id:
        raise HTTPException(status_code=400, detail="Must be scoped to a Tenant")
        
    webhook_dict = webhook.dict()
    webhook_dict["tenantId"] = tenant_id
    
    result = await webhooks_collection.insert_one(webhook_dict)
    
    return {
        "success": True,
        "webhookId": str(result.inserted_id)
    }
