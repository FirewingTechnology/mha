"""
Security Audit Logger — Phase 10
Logs all critical payment security events to the audit_logs collection.
"""
from datetime import datetime, timezone
from typing import Optional, Any
from app.database.mongo import db

audit_collection = db["audit_logs"]


async def log_security_event(
    event_type: str,
    user_id: Optional[str] = None,
    ip_address: Optional[str] = None,
    details: Optional[Any] = None,
):
    """
    Append-only security audit log. Never raises — failure to log must
    never block a payment flow.
    """
    try:
        doc = {
            "timestamp": datetime.now(timezone.utc),
            "event_type": event_type,
            "user_id": user_id,
            "ip_address": ip_address,
            "details": details or {},
        }
        await audit_collection.insert_one(doc)
    except Exception as exc:
        # Logging itself must never crash the caller
        import logging
        logging.getLogger("security_logger").error(
            "Failed to write audit log: %s", exc
        )


# ── Typed helper constants ────────────────────────────────────────────────────
INVALID_SIGNATURE   = "INVALID_RAZORPAY_SIGNATURE"
AMOUNT_MISMATCH     = "PAYMENT_AMOUNT_MISMATCH"
OWNERSHIP_MISMATCH  = "PAYMENT_OWNERSHIP_MISMATCH"
DUPLICATE_CALLBACK  = "DUPLICATE_PAYMENT_CALLBACK"
DUPLICATE_REFUND    = "DUPLICATE_REFUND"
REFUND_INITIATED    = "REFUND_INITIATED"
PAYMENT_SUCCESS     = "PAYMENT_SUCCESS"
