from fastapi import Request
from starlette.middleware.base import BaseHTTPMiddleware
from typing import Optional
from contextvars import ContextVar

# ContextVar to store the current tenant across async executions
current_tenant_id: ContextVar[Optional[str]] = ContextVar("current_tenant_id", default=None)

class TenantMiddleware(BaseHTTPMiddleware):
    """
    Middleware that intercepts all incoming requests to determine the active Tenant Organization.
    It expects 'X-Tenant-ID' in the header, defaulting to None (Global Marketplace).
    """
    async def dispatch(self, request: Request, call_next):
        tenant_id = request.headers.get("X-Tenant-ID")
        
        # Set the context for the duration of this request
        token = current_tenant_id.set(tenant_id)
        
        try:
            response = await call_next(request)
            return response
        finally:
            # Reset context
            current_tenant_id.reset(token)

def get_tenant_filter() -> dict:
    """
    Utility function used across MongoDB queries to automatically scope data to the current tenant.
    If no tenant is active, it doesn't apply the filter.
    """
    t_id = current_tenant_id.get()
    if t_id:
        return {"tenantId": t_id}
    return {}
