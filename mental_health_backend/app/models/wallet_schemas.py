from pydantic import BaseModel, Field
from typing import Optional
from datetime import datetime

class WalletTransactionBase(BaseModel):
    fromUserId: str
    toUserId: str
    amount: float
    type: str = Field(..., description="credit, debit, hold, release")
    reason: str
    timestamp: datetime = Field(default_factory=datetime.utcnow)

class WalletTransactionCreate(WalletTransactionBase):
    pass

class WalletTransactionResponse(WalletTransactionBase):
    id: str = Field(..., alias="_id")

class WalletBase(BaseModel):
    userId: str
    balance: float = 0.0
    reservedAmount: float = 0.0
    totalDeposited: float = 0.0
    totalUsed: float = 0.0
    createdAt: datetime = Field(default_factory=datetime.utcnow)
    updatedAt: datetime = Field(default_factory=datetime.utcnow)

class WalletResponse(WalletBase):
    id: str = Field(..., alias="_id")
