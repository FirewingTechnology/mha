from pydantic import BaseModel, Field
from typing import Optional, List, Literal
from datetime import datetime


class CanonicalChatMessage(BaseModel):
    messageId: str
    clientMessageId: Optional[str] = None
    sessionId: str
    senderId: str
    senderRole: str = "user"
    receiverId: str
    receiverRole: Optional[str] = None
    text: str
    type: str = "text"
    createdAt: str
    serverTimestamp: str
    deliveredAt: Optional[str] = None
    readAt: Optional[str] = None
    status: str = "sent"  # "sending", "sent", "delivered", "read", "failed"


class ChatMessageAck(BaseModel):
    status: str = "sent"
    messageId: str
    clientMessageId: Optional[str] = None
    sessionId: str
    serverTimestamp: str


class MessageDeliveredPayload(BaseModel):
    sessionId: str
    messageId: Optional[str] = None
    messageIds: Optional[List[str]] = None
    deliveredAt: str
    recipientId: str
    status: str = "delivered"


class MessageReadPayload(BaseModel):
    sessionId: str
    messageId: Optional[str] = None
    messageIds: Optional[List[str]] = None
    readAt: str
    readBy: str
    status: str = "read"


class ReceiverInfo(BaseModel):
    username: str
    email: str
    phoneNumber: str
    role: str
    gender: str


class ChatMessageCreate(BaseModel):
    receiver_id: str
    content: str


class ChatMessage(BaseModel):
    content: str
    receiver_id: str


class ChatResponse(BaseModel):
    id: str
    room_id: str
    sender_id: str
    receiver_id: str
    message: str
    timestamp: datetime
    delivered: Optional[bool] = False
    read: Optional[bool] = False
    deleted: Optional[bool] = False

    class Config:
        orm_mode = True
        json_encoders = {
            datetime: lambda v: v.isoformat()
        }


class ChatConversation(BaseModel):
    room_id: str
    latest_message: ChatResponse
    unread_count: int


class UserStatus(BaseModel):
    user_id: str
    status: str  # 'online' or 'offline'