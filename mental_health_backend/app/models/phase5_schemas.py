from pydantic import BaseModel, Field
from typing import Optional, List
from datetime import datetime

# ─── Settlement Engine ────────────────────────────────────────────────────────
class SettlementBase(BaseModel):
    professionalId: str
    role: str
    amount: float
    status: str = Field(default="pending", description="pending, processing, completed, rejected")
    requestedAt: datetime = Field(default_factory=datetime.utcnow)
    processedAt: Optional[datetime] = None
    bankAccountId: Optional[str] = None
    transactionId: Optional[str] = None
    tdsAmount: float = 0.0
    gstAmount: float = 0.0
    netAmount: float = 0.0
    adminNotes: Optional[str] = None

class SettlementCreate(SettlementBase):
    pass

class SettlementResponse(SettlementBase):
    id: str = Field(..., alias="_id")

# ─── Commission Rules ─────────────────────────────────────────────────────────
class CommissionRuleBase(BaseModel):
    ruleName: str
    targetRole: Optional[str] = None # Apply to specific role, or null for global
    targetCategory: Optional[str] = None
    platformCommissionPercent: float = 20.0
    tdsPercent: float = 10.0
    gstPercent: float = 18.0
    isActive: bool = True
    createdAt: datetime = Field(default_factory=datetime.utcnow)

class CommissionRuleResponse(CommissionRuleBase):
    id: str = Field(..., alias="_id")

# ─── Pricing Rules (Dynamic Pricing) ──────────────────────────────────────────
class PricingRuleBase(BaseModel):
    professionalId: str
    surgeMultiplier: float = 1.0 # e.g. 1.2x on weekends
    weekendPricingActive: bool = False
    festivalPricingActive: bool = False
    adminOverrideActive: bool = False
    active: bool = True
    updatedAt: datetime = Field(default_factory=datetime.utcnow)

class PricingRuleResponse(PricingRuleBase):
    id: str = Field(..., alias="_id")

# ─── Professional CRM ──────────────────────────────────────────────────────────
class ExpertFollowerBase(BaseModel):
    userId: str
    expertId: str
    followedAt: datetime = Field(default_factory=datetime.utcnow)

# ─── Refund Requests ───────────────────────────────────────────────────────────
class RefundRequestBase(BaseModel):
    sessionId: str
    userId: str
    expertId: str
    amount: float
    reason: str
    status: str = Field(default="pending", description="pending, approved, rejected")
    createdAt: datetime = Field(default_factory=datetime.utcnow)
    resolvedAt: Optional[datetime] = None
