from pydantic import BaseModel, Field
from typing import Optional, List, Dict, Any
from datetime import datetime

# ─── Creator Economy ─────────────────────────────────────────────────────────
class CourseBase(BaseModel):
    expertId: str
    title: str
    description: str
    price: float = 0.0
    category: str
    tags: List[str] = []
    contentUrls: List[str] = []  # Array of video/pdf links
    published: bool = False
    createdAt: datetime = Field(default_factory=datetime.utcnow)
    
# ─── Communities ─────────────────────────────────────────────────────────────
class CommunityBase(BaseModel):
    name: str
    description: str
    creatorId: str
    tags: List[str] = []
    isPremium: bool = False
    subscriptionPrice: float = 0.0
    memberCount: int = 0
    createdAt: datetime = Field(default_factory=datetime.utcnow)

class PostBase(BaseModel):
    communityId: str
    authorId: str
    content: str
    mediaUrls: List[str] = []
    likesCount: int = 0
    createdAt: datetime = Field(default_factory=datetime.utcnow)

# ─── Enterprise ──────────────────────────────────────────────────────────────
class EnterpriseSponsorBase(BaseModel):
    companyName: str
    adminUserId: str
    allocatedBudget: float = 0.0
    activeEmployees: int = 0
    createdAt: datetime = Field(default_factory=datetime.utcnow)

# ─── Subscriptions & Gamification ────────────────────────────────────────────
class SubscriptionBase(BaseModel):
    userId: str
    planId: str
    tier: str = Field(default="monthly", description="monthly, weekly, annual")
    active: bool = True
    expiresAt: datetime
    createdAt: datetime = Field(default_factory=datetime.utcnow)

class ExpertBadgeBase(BaseModel):
    expertId: str
    badgeName: str
    awardedAt: datetime = Field(default_factory=datetime.utcnow)

# ─── AI Processing ───────────────────────────────────────────────────────────
class SessionSummaryBase(BaseModel):
    sessionId: str
    expertId: str
    userId: str
    aiSummary: str
    actionItems: List[str] = []
    moodTrend: str = "Neutral"
    riskFlags: List[str] = []
    expertEdited: bool = False
    createdAt: datetime = Field(default_factory=datetime.utcnow)

class AIRecommendationScore(BaseModel):
    userId: str
    expertId: str
    matchScore: float = Field(..., ge=0.0, le=1.0)
    reasons: List[str] = []
    generatedAt: datetime = Field(default_factory=datetime.utcnow)
    
class RiskScoreBase(BaseModel):
    userId: str
    score: float = Field(..., ge=0.0, le=100.0) # 0 = safe, 100 = high risk
    flags: List[str] = []
    lastEvaluated: datetime = Field(default_factory=datetime.utcnow)
