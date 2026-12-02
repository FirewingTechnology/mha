"""
Razorpay Pydantic schemas — Phase 1, 4, 9
"""
from pydantic import BaseModel, Field
from typing import Optional
from datetime import datetime


class RazorpayCallbackRequest(BaseModel):
    """
    Payload sent by the frontend after Razorpay checkout succeeds.
    All three fields are MANDATORY — the backend will verify the HMAC
    signature before touching the database.
    """
    razorpay_order_id: str
    razorpay_payment_id: str
    razorpay_signature: str
    appointment_id: str          # used for ownership + amount validation
    idempotency_key: str         # client-generated UUID per checkout attempt


class RazorpayOrderCreate(BaseModel):
    """
    Body sent by the frontend to create a Razorpay order on the backend.
    The backend fetches the real amount; the frontend amount is ignored.
    """
    appointment_id: str
    currency: str = "INR"
    notes: Optional[dict] = None


class RefundRequest(BaseModel):
    """
    Refund trigger payload (admin / system).
    """
    razorpay_payment_id: str
    appointment_id: str
    refund_idempotency_key: str  # client-generated UUID per refund attempt
    reason: Optional[str] = "cancelled_appointment"
    amount: Optional[int] = None  # paise; None = full refund


class RazorpayWalletOrderCreate(BaseModel):
    """
    Body sent by the frontend to create a Razorpay order for wallet top-up.
    Unlike appointments, the frontend dictates the top-up amount.
    """
    amount_inr: float
    currency: str = "INR"
    notes: Optional[dict] = None


class RazorpayWalletCallbackRequest(BaseModel):
    """
    Payload sent by the frontend after a Wallet top-up Razorpay checkout succeeds.
    """
    razorpay_order_id: str
    razorpay_payment_id: str
    razorpay_signature: str
    idempotency_key: str  # client-generated UUID per checkout attempt
