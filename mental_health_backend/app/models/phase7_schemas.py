from pydantic import BaseModel, Field, HttpUrl
from typing import Optional, List, Dict, Any
from datetime import datetime

# ─── Multi-Tenant Organization ───────────────────────────────────────────────
class TenantBase(BaseModel):
    name: str
    domain: str
    tenantType: str = Field(default="clinic", description="clinic, hospital, university, corporate, ngo")
    adminUserId: str
    branding: Dict[str, str] = Field(default_factory=lambda: {"primaryColor": "#000000", "logoUrl": ""})
    localization: Dict[str, str] = Field(default_factory=lambda: {"language": "en", "currency": "USD", "timezone": "UTC"})
    isActive: bool = True
    createdAt: datetime = Field(default_factory=datetime.utcnow)

# ─── RBAC 2.0 ────────────────────────────────────────────────────────────────
class RoleBase(BaseModel):
    tenantId: Optional[str] = None # null means global role
    roleName: str
    permissions: List[str] = [] # e.g. ["manage_users", "view_revenue", "issue_refunds"]
    createdAt: datetime = Field(default_factory=datetime.utcnow)

# ─── API Platform ────────────────────────────────────────────────────────────
class APIKeyBase(BaseModel):
    tenantId: str
    name: str
    keyHash: str
    scopes: List[str] = ["read", "write"]
    expiresAt: Optional[datetime] = None
    createdAt: datetime = Field(default_factory=datetime.utcnow)

class WebhookBase(BaseModel):
    tenantId: str
    url: HttpUrl
    events: List[str] = ["session.started", "session.ended", "wallet.recharged"]
    secret: str
    isActive: bool = True
    createdAt: datetime = Field(default_factory=datetime.utcnow)

# ─── Workflow Engine ─────────────────────────────────────────────────────────
class WorkflowBase(BaseModel):
    tenantId: str
    name: str
    triggerEvent: str
    conditions: List[Dict[str, Any]] = []
    actions: List[Dict[str, Any]] = []
    isActive: bool = True
    createdAt: datetime = Field(default_factory=datetime.utcnow)

# ─── Data Warehouse / Observability ──────────────────────────────────────────
class DailySnapshotBase(BaseModel):
    tenantId: Optional[str] = None
    date: datetime
    metrics: Dict[str, Any] = {}
    
class ExchangeRateBase(BaseModel):
    baseCurrency: str = "USD"
    targetCurrency: str
    rate: float
    updatedAt: datetime = Field(default_factory=datetime.utcnow)
