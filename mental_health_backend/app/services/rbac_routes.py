from fastapi import APIRouter, Depends, HTTPException
from typing import List, Dict, Any
from app.database.mongo import db, roles_collection
from app.models.phase7_schemas import RoleBase
from app.utils.dependencies import get_admin_user
from app.utils.tenant_middleware import get_tenant_filter

router = APIRouter(prefix="/api/rbac", tags=["RBAC 2.0 Engine"])

@router.post("/roles", response_model=dict)
async def create_role(
    role: RoleBase,
    admin_user: dict = Depends(get_admin_user)
):
    """
    Creates a new custom role. Bound to a tenant if X-Tenant-ID is provided in headers, 
    otherwise created as a Global role.
    """
    role_dict = role.dict()
    
    # Auto-inject Tenant ID if request came through the middleware
    t_filter = get_tenant_filter()
    if t_filter:
        role_dict["tenantId"] = t_filter["tenantId"]
        
    # Prevent duplicate role names inside the same tenant scope
    existing = await roles_collection.find_one({"roleName": role.roleName, "tenantId": role_dict.get("tenantId")})
    if existing:
        raise HTTPException(status_code=400, detail="Role already exists in this scope")

    result = await roles_collection.insert_one(role_dict)
    
    return {
        "success": True,
        "roleId": str(result.inserted_id)
    }

@router.get("/roles")
async def list_roles():
    """
    Lists all roles available to the current scope.
    """
    query = get_tenant_filter()
    # Always include global roles (tenantId = null) along with tenant-specific ones
    if query:
        query = {"$or": [query, {"tenantId": None}]}
        
    cursor = roles_collection.find(query)
    roles = await cursor.to_list(length=100)
    
    for r in roles:
        r["_id"] = str(r["_id"])
        
    return {"success": True, "roles": roles}
