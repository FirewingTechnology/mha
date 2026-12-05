from fastapi import Request
from starlette.middleware.base import BaseHTTPMiddleware
from typing import Optional
from contextvars import ContextVar

# ContextVar to store the trusted active tenant across async executions
current_tenant_id: ContextVar[Optional[str]] = ContextVar("current_tenant_id", default=None)


class TenantMiddleware(BaseHTTPMiddleware):
    """
    Middleware that initializes and resets the per-request tenant ContextVar.
    Tenant identity is never blindly trusted from unverified client headers;
    authenticated requests bind `current_tenant_id` in `auth_guard.py`.
    """
    async def dispatch(self, request: Request, call_next):
        token = current_tenant_id.set(None)
        try:
            response = await call_next(request)
            return response
        finally:
            current_tenant_id.reset(token)


def get_tenant_filter() -> dict:
    """
    Utility function used across MongoDB queries to scope data to the trusted current tenant.
    """
    t_id = current_tenant_id.get()
    if t_id:
        return {"tenantId": t_id}
    return {}
