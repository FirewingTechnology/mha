from pydantic import BaseModel, Field
from typing import Optional
from datetime import datetime

class QueueBase(BaseModel):
    userId: str
    expertId: str
    expertRole: str
    status: str = Field(default="waiting", description="waiting, notified, joined, abandoned, completed")
    joinedAt: datetime = Field(default_factory=datetime.utcnow)
    notifiedAt: Optional[datetime] = None

class QueueCreate(QueueBase):
    pass

class QueueUpdate(BaseModel):
    status: Optional[str] = None
    notifiedAt: Optional[datetime] = None

class QueueResponse(QueueBase):
    id: str = Field(..., alias="_id")
    createdAt: datetime
    updatedAt: datetime
