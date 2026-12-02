from pydantic import BaseModel, Field
from typing import Optional
from datetime import datetime

class LiveSessionBase(BaseModel):
    userId: str
    expertId: str
    expertRole: str
    sessionType: str = Field(..., description="chat, voice, or video")
    startTime: datetime = Field(default_factory=datetime.utcnow)
    endTime: Optional[datetime] = None
    durationMinutes: int = 0
    totalCost: float = 0.0
    status: str = Field(default="active", description="active, completed, ended_insufficient_balance, error")
    reservedAmount: float = 0.0
    ratePerMinute: float

class LiveSessionCreate(LiveSessionBase):
    pass

class LiveSessionUpdate(BaseModel):
    endTime: Optional[datetime] = None
    durationMinutes: Optional[int] = None
    totalCost: Optional[float] = None
    status: Optional[str] = None
    reservedAmount: Optional[float] = None

class LiveSessionResponse(LiveSessionBase):
    id: str = Field(..., alias="_id")
    createdAt: datetime
    updatedAt: datetime
