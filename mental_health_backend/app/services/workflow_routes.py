from fastapi import APIRouter, Depends, HTTPException
from app.database.mongo import db, workflows_collection
from app.models.phase7_schemas import WorkflowBase
from app.utils.dependencies import get_admin_user
from app.utils.tenant_middleware import get_tenant_filter

router = APIRouter(prefix="/api/workflows", tags=["Workflow Automation Engine"])

@router.post("/", response_model=dict)
async def create_workflow(
    workflow: WorkflowBase,
    admin_user: dict = Depends(get_admin_user)
):
    """
    Registers an automated workflow rule.
    Example: 
      triggerEvent: "session.ended"
      conditions: [{"field": "duration", "operator": "<", "value": 3}]
      actions: [{"type": "refund_wallet", "percentage": 100}]
    """
    t_filter = get_tenant_filter()
    tenant_id = t_filter.get("tenantId")
    if not tenant_id:
        raise HTTPException(status_code=400, detail="Must be scoped to a Tenant")

    wf_dict = workflow.dict()
    wf_dict["tenantId"] = tenant_id
    
    result = await workflows_collection.insert_one(wf_dict)
    
    return {
        "success": True,
        "workflowId": str(result.inserted_id)
    }

@router.get("/")
async def list_workflows():
    t_filter = get_tenant_filter()
    if not t_filter:
        raise HTTPException(status_code=400, detail="Must be scoped to a Tenant")
        
    cursor = workflows_collection.find(t_filter)
    results = await cursor.to_list(length=50)
    for r in results:
        r["_id"] = str(r["_id"])
        
    return {"success": True, "workflows": results}
