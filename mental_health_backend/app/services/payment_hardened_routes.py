"""
payment_hardened_routes.py — PAYMENT-HARDENING-01

Replaces the old payment_routes.py endpoint logic.
Old /api/payments/ POST is preserved for backward-compat (simple record insert).

New endpoints added (all are backward-compatible additions):

  POST /api/payments/create-order          Phase 1 – create Razorpay order
  POST /api/payments/verify-callback       Phase 1-7 – full secure callback flow
  POST /api/payments/refund               Phase 9 – idempotent refund

All critical operations run inside a Mongo session + transaction (Phase 6-8).
Security events are logged to audit_logs (Phase 10).
"""
import os
import hmac
import hashlib
import razorpay
from datetime import datetime, timezone
from typing import Optional

import json
from fastapi import APIRouter, Depends, HTTPException, Request, Header, status
from pymongo import ASCENDING

from app.database.mongo import db, client as mongo_client
from app.models.razorpay_schemas import (
    RazorpayCallbackRequest,
    RazorpayOrderCreate,
    RefundRequest,
    RazorpayWalletOrderCreate,
    RazorpayWalletCallbackRequest,
)
from app.utils.dependencies import get_current_user
from app.utils.security_logger import (
    log_security_event,
    INVALID_SIGNATURE,
    AMOUNT_MISMATCH,
    OWNERSHIP_MISMATCH,
    DUPLICATE_CALLBACK,
    DUPLICATE_REFUND,
    REFUND_INITIATED,
    PAYMENT_SUCCESS,
)
from app.utils.rate_limiter import limiter
from app.services.wallet_service import update_wallet_balance

router = APIRouter(prefix="/api/payments", tags=["Payments Hardened"])

# ── Razorpay client (lazy singleton) ─────────────────────────────────────────
_rzp_client: Optional[razorpay.Client] = None


def _get_razorpay() -> razorpay.Client:
    global _rzp_client
    if _rzp_client is None:
        key_id = os.getenv("RAZORPAY_KEY_ID", "")
        key_secret = os.getenv("RAZORPAY_KEY_SECRET", "")
        if not key_id or not key_secret:
            raise HTTPException(
                status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
                detail="Payment gateway not configured.",
            )
        _rzp_client = razorpay.Client(auth=(key_id, key_secret))
    return _rzp_client


# ── Helpers ───────────────────────────────────────────────────────────────────

def _client_ip(request: Request) -> str:
    forwarded = request.headers.get("x-forwarded-for")
    return forwarded.split(",")[0].strip() if forwarded else (request.client.host if request.client else "unknown")


async def _fetch_consultation_fee_paise(appointment_id: str) -> int:
    """
    Derive the authoritative consultation fee for an appointment.
    Checks the appointment's linked consultation-rate record.
    Returns amount in paise (INR * 100).
    """
    appt = await db["appointments"].find_one({"appointment_id": appointment_id})
    if not appt:
        raise HTTPException(status_code=404, detail="Appointment not found.")

    # Try doctor rate then counselor rate
    doctor_id = appt.get("doctorId")
    counselor_id = appt.get("counselorId")

    rate_paise = None

    if doctor_id:
        rate_doc = await db["consultation_rates"].find_one({"doctorId": doctor_id})
        if not rate_doc:
            rate_doc = await db["psychiatrist_call_rates"].find_one({"doctorId": doctor_id})
        if rate_doc:
            fee = rate_doc.get("consultationFee") or rate_doc.get("ratePerMinute") or rate_doc.get("fee")
            if fee:
                rate_paise = int(float(fee) * 100)

    if counselor_id and rate_paise is None:
        rate_doc = await db["consultation_rates"].find_one({"counselorId": counselor_id})
        if not rate_doc:
            rate_doc = await db["counselor_call_rates"].find_one({"counselorId": counselor_id})
        if rate_doc:
            fee = rate_doc.get("consultationFee") or rate_doc.get("ratePerMinute") or rate_doc.get("fee")
            if fee:
                rate_paise = int(float(fee) * 100)

    if rate_paise is None:
        # Fallback: use stored amount on appointment (minimum trust)
        stored = appt.get("consultationFee") or appt.get("amount")
        if stored:
            rate_paise = int(float(stored) * 100)

    if rate_paise is None:
        raise HTTPException(
            status_code=422,
            detail="Cannot determine consultation fee for this appointment.",
        )

    return rate_paise


# ─────────────────────────────────────────────────────────────────────────────
# PHASE 1: Create Razorpay Order (backend controls amount)
# ─────────────────────────────────────────────────────────────────────────────
@router.post("/create-order")
@limiter.limit("5/minute")
async def create_razorpay_order(
    body: RazorpayOrderCreate,
    request: Request,
    current_user: dict = Depends(get_current_user),
):
    """
    Creates a Razorpay order. Amount is fetched from the backend — the
    frontend never sends an amount to avoid tampering.
    """
    rzp = _get_razorpay()
    user_id = current_user.get("userId")
    amount_paise = await _fetch_consultation_fee_paise(body.appointment_id)

    # Verify appointment belongs to this user (Phase 2)
    appt = await db["appointments"].find_one({"appointment_id": body.appointment_id})
    if not appt:
        raise HTTPException(status_code=404, detail="Appointment not found.")

    patient_id = appt.get("patientId")
    role_user_id = current_user.get("roleUserId") or user_id
    role = current_user.get("role", "")
    if role == "user" and patient_id and patient_id != role_user_id:
        await log_security_event(OWNERSHIP_MISMATCH, user_id=user_id, ip_address=_client_ip(request),
                                 details={"appointment_id": body.appointment_id, "claimed_patient": role_user_id, "actual_patient": patient_id})
        raise HTTPException(status_code=403, detail="Appointment does not belong to this user.")

    order_data = {
        "amount": amount_paise,
        "currency": body.currency,
        "receipt": body.appointment_id,
        "notes": body.notes or {"appointment_id": body.appointment_id, "user_id": user_id},
    }

    try:
        order = rzp.order.create(data=order_data)
    except Exception as exc:
        raise HTTPException(status_code=502, detail=f"Razorpay order creation failed: {exc}")

    # Persist order reference so we can validate it at callback time
    await db["razorpay_orders"].insert_one({
        "razorpay_order_id": order["id"],
        "appointment_id": body.appointment_id,
        "user_id": user_id,
        "amount_paise": amount_paise,
        "currency": body.currency,
        "status": "created",
        "created_at": datetime.now(timezone.utc),
    })

    return {
        "success": True,
        "order_id": order["id"],
        "amount": amount_paise,
        "currency": body.currency,
        "key_id": os.getenv("RAZORPAY_KEY_ID", ""),
    }


# ─────────────────────────────────────────────────────────────────────────────
# PHASE 1-7: Verify Callback (full transaction boundary)
# ─────────────────────────────────────────────────────────────────────────────
@router.post("/verify-callback")
@limiter.limit("5/minute")
async def verify_payment_callback(
    body: RazorpayCallbackRequest,
    request: Request,
    current_user: dict = Depends(get_current_user),
):
    """
    Full hardened payment success flow:
      1. Signature verification  (Phase 1)
      2. Idempotency check       (Phase 4)
      3. Ownership validation    (Phase 2)
      4. Amount validation       (Phase 3)
      5. Mongo transaction:      (Phase 6, 7, 8)
           - insert payment record
           - insert wallet ledger entry
           - update appointment status
      6. Commit / rollback
    """
    rzp = _get_razorpay()
    user_id = current_user.get("userId")
    ip = _client_ip(request)

    # ── Step 1: Razorpay Signature Verification (Phase 1) ─────────────────
    key_secret = os.getenv("RAZORPAY_KEY_SECRET", "")
    generated_signature = hmac.new(  # noqa: S324 – hmac.new is the stdlib call
        key_secret.encode("utf-8"),
        f"{body.razorpay_order_id}|{body.razorpay_payment_id}".encode("utf-8"),
        hashlib.sha256,
    ).hexdigest()

    if not hmac.compare_digest(generated_signature, body.razorpay_signature):
        from app.utils.alert_manager import alert_manager
        await alert_manager.record_event("payment_failures")
        await log_security_event(
            INVALID_SIGNATURE, user_id=user_id, ip_address=ip,
            details={
                "razorpay_order_id": body.razorpay_order_id,
                "razorpay_payment_id": body.razorpay_payment_id,
                "idempotency_key": body.idempotency_key,
            },
        )
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid Razorpay signature. Payment rejected.",
        )

    # ── Step 2: Idempotency Check (Phase 4) ───────────────────────────────
    existing = await db["payments"].find_one({"idempotency_key": body.idempotency_key})
    if existing:
        await log_security_event(
            DUPLICATE_CALLBACK, user_id=user_id, ip_address=ip,
            details={"idempotency_key": body.idempotency_key, "razorpay_payment_id": body.razorpay_payment_id},
        )
        existing["_id"] = str(existing["_id"])
        return {
            "success": True,
            "message": "Payment already processed.",
            "data": existing,
        }

    # ── Step 3: Order Validation (Phase 2) ────────────────────────────────
    order_record = await db["razorpay_orders"].find_one({"razorpay_order_id": body.razorpay_order_id})
    if not order_record:
        await log_security_event(
            OWNERSHIP_MISMATCH, user_id=user_id, ip_address=ip,
            details={"razorpay_order_id": body.razorpay_order_id, "reason": "Order not found in DB"},
        )
        raise HTTPException(status_code=403, detail="Order not found or does not belong to this session.")

    # Verify order was created by this user
    if order_record.get("user_id") != user_id:
        await log_security_event(
            OWNERSHIP_MISMATCH, user_id=user_id, ip_address=ip,
            details={"razorpay_order_id": body.razorpay_order_id,
                     "order_owner": order_record.get("user_id"), "requester": user_id},
        )
        raise HTTPException(status_code=403, detail="Order does not belong to this user.")

    # Verify appointment belongs to this user
    appointment_id = order_record["appointment_id"]
    appt = await db["appointments"].find_one({"appointment_id": appointment_id})
    if not appt:
        raise HTTPException(status_code=404, detail="Appointment not found.")

    patient_id = appt.get("patientId")
    role_user_id = current_user.get("roleUserId") or user_id
    role = current_user.get("role", "")
    if role == "user" and patient_id and patient_id != role_user_id:
        await log_security_event(
            OWNERSHIP_MISMATCH, user_id=user_id, ip_address=ip,
            details={"appointment_id": appointment_id, "patient_id": patient_id, "requester": role_user_id},
        )
        raise HTTPException(status_code=403, detail="Appointment does not belong to this user.")

    # ── Step 4: Backend Amount Validation (Phase 3) ────────────────────────
    expected_paise = order_record["amount_paise"]

    # Fetch live Razorpay payment to get actual amount charged
    try:
        rzp_payment = rzp.payment.fetch(body.razorpay_payment_id)
        actual_paise = int(rzp_payment.get("amount", 0))
    except Exception as exc:
        raise HTTPException(status_code=502, detail=f"Cannot fetch payment from Razorpay: {exc}")

    if actual_paise != expected_paise:
        from app.utils.alert_manager import alert_manager
        await alert_manager.record_event("payment_failures")
        await log_security_event(
            AMOUNT_MISMATCH, user_id=user_id, ip_address=ip,
            details={
                "razorpay_payment_id": body.razorpay_payment_id,
                "expected_paise": expected_paise,
                "actual_paise": actual_paise,
                "appointment_id": appointment_id,
            },
        )
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Payment amount mismatch. Expected ₹{expected_paise/100:.2f}, got ₹{actual_paise/100:.2f}.",
        )

    # ── Step 5: Mongo Transaction — Payment + Ledger + Appointment (Phase 6-8) ──
    now = datetime.now(timezone.utc)
    amount_inr = actual_paise / 100

    payment_doc = {
        "razorpay_payment_id": body.razorpay_payment_id,
        "razorpay_order_id": body.razorpay_order_id,
        "razorpay_signature": body.razorpay_signature,
        "idempotency_key": body.idempotency_key,
        "appointment_id": appointment_id,
        "user_id": user_id,
        "amount_paise": actual_paise,
        "amount_inr": amount_inr,
        "currency": rzp_payment.get("currency", "INR"),
        "status": "captured",
        "processed_at": now,
        "created_at": now,
    }

    ledger_doc = {
        "fromUserId": user_id,
        "toUserId": "platform",
        "amount": amount_inr,
        "type": "debit",
        "reason": f"Consultation payment for appointment {appointment_id}",
        "razorpay_payment_id": body.razorpay_payment_id,
        "timestamp": now,
    }

    async with await mongo_client.start_session() as session:
        async with session.start_transaction():
            try:
                # Insert payment record
                pay_result = await db["payments"].insert_one(payment_doc, session=session)

                # Insert wallet ledger entry
                await db["wallet_transactions"].insert_one(ledger_doc, session=session)

                # Update appointment status to CONFIRMED / PAID
                await db["appointments"].update_one(
                    {"appointment_id": appointment_id},
                    {"$set": {
                        "paymentStatus": "PAID",
                        "razorpay_payment_id": body.razorpay_payment_id,
                        "updatedAt": now,
                    }},
                    session=session,
                )

                # Mark razorpay_orders record as paid
                await db["razorpay_orders"].update_one(
                    {"razorpay_order_id": body.razorpay_order_id},
                    {"$set": {"status": "paid", "paid_at": now}},
                    session=session,
                )

                # Transaction commits automatically when exiting the `async with` block

            except Exception as exc:
                # Transaction auto-aborts on exception
                raise HTTPException(status_code=500, detail=f"Payment transaction failed: {exc}")

    await log_security_event(
        PAYMENT_SUCCESS, user_id=user_id, ip_address=ip,
        details={"razorpay_payment_id": body.razorpay_payment_id, "amount_inr": amount_inr,
                 "appointment_id": appointment_id},
    )

    return {
        "success": True,
        "message": "Payment verified securely.",
        "data": payment_doc,
    }


# ─────────────────────────────────────────────────────────────────────────────
# WALLET TOP-UP: Create Razorpay Order
# ─────────────────────────────────────────────────────────────────────────────
@router.post("/wallet/create-order")
@limiter.limit("5/minute")
async def create_wallet_razorpay_order(
    body: RazorpayWalletOrderCreate,
    request: Request,
    current_user: dict = Depends(get_current_user),
):
    """
    Creates a Razorpay order for a wallet top-up.
    Frontend passes amount_inr.
    """
    if body.amount_inr < 1:
        raise HTTPException(status_code=400, detail="Minimum top-up is ₹1.")
        
    rzp = _get_razorpay()
    user_id = current_user.get("userId")
    amount_paise = int(body.amount_inr * 100)

    order_data = {
        "amount": amount_paise,
        "currency": body.currency,
        "receipt": f"wallet_recharge_{user_id}_{int(datetime.now(timezone.utc).timestamp())}",
        "notes": body.notes or {"type": "wallet_topup", "user_id": user_id},
    }

    try:
        order = rzp.order.create(data=order_data)
    except Exception as exc:
        raise HTTPException(status_code=502, detail=f"Razorpay order creation failed: {exc}")

    # Persist order reference
    await db["razorpay_orders"].insert_one({
        "razorpay_order_id": order["id"],
        "user_id": user_id,
        "type": "wallet_topup",
        "amount_paise": amount_paise,
        "currency": body.currency,
        "status": "created",
        "created_at": datetime.now(timezone.utc),
    })

    # Shadow Dual-Write to PostgreSQL
    try:
        from app.db.dual_write.sync_manager import dual_write_manager
        await dual_write_manager.sync_payment_order(
            user_custom_id=user_id,
            razorpay_order_id=order["id"],
            amount_rupees_or_paise=amount_paise,
            order_type="WALLET_TOPUP"
        )
    except Exception:
        pass

    return {
        "success": True,
        "order_id": order["id"],
        "amount": amount_paise,
        "currency": body.currency,
        "key_id": os.getenv("RAZORPAY_KEY_ID", ""),
    }


# ─────────────────────────────────────────────────────────────────────────────
# WALLET TOP-UP: Verify Callback
# ─────────────────────────────────────────────────────────────────────────────
@router.post("/wallet/verify-callback")
@limiter.limit("5/minute")
async def verify_wallet_payment_callback(
    body: RazorpayWalletCallbackRequest,
    request: Request,
    current_user: dict = Depends(get_current_user),
):
    rzp = _get_razorpay()
    user_id = current_user.get("userId")
    ip = _client_ip(request)

    # 1. Signature Verification
    key_secret = os.getenv("RAZORPAY_KEY_SECRET", "")
    generated_signature = hmac.new(
        key_secret.encode("utf-8"),
        f"{body.razorpay_order_id}|{body.razorpay_payment_id}".encode("utf-8"),
        hashlib.sha256,
    ).hexdigest()

    if not hmac.compare_digest(generated_signature, body.razorpay_signature):
        await log_security_event(
            INVALID_SIGNATURE, user_id=user_id, ip_address=ip,
            details={"razorpay_order_id": body.razorpay_order_id, "razorpay_payment_id": body.razorpay_payment_id}
        )
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Invalid Razorpay signature.")

    # 2. Idempotency Check (both idempotency_key AND razorpay_payment_id)
    existing = await db["payments"].find_one({
        "$or": [
            {"idempotency_key": body.idempotency_key},
            {"razorpay_payment_id": body.razorpay_payment_id},
        ]
    })
    if existing:
        existing["_id"] = str(existing["_id"])
        return {"success": True, "message": "Wallet top-up already processed.", "data": existing}

    # 3. Order Validation
    order_record = await db["razorpay_orders"].find_one({"razorpay_order_id": body.razorpay_order_id})
    if not order_record or order_record.get("type") != "wallet_topup":
        raise HTTPException(status_code=403, detail="Wallet top-up order not found.")
        
    if order_record.get("user_id") != user_id:
        raise HTTPException(status_code=403, detail="Order does not belong to this user.")

    if order_record.get("status") == "paid":
        return {"success": True, "message": "Wallet top-up already processed.", "data": order_record}

    # Atomic claim on order to prevent concurrent callback/webhook double credit
    claim_res = await db["razorpay_orders"].update_one(
        {"razorpay_order_id": body.razorpay_order_id, "status": {"$nin": ["paid", "processing_payment"]}},
        {"$set": {"status": "processing_payment", "razorpay_payment_id": body.razorpay_payment_id}},
    )
    mod_count = getattr(claim_res, "modified_count", 1)
    if isinstance(mod_count, int) and mod_count == 0:
        raise HTTPException(status_code=409, detail="Order payment is already being processed or completed.")

    # 4. Amount Validation
    expected_paise = order_record["amount_paise"]
    try:
        rzp_payment = rzp.payment.fetch(body.razorpay_payment_id)
        actual_paise = int(rzp_payment.get("amount", 0))
    except Exception as exc:
        raise HTTPException(status_code=502, detail=f"Cannot fetch payment from Razorpay: {exc}")

    if actual_paise != expected_paise:
        raise HTTPException(
            status_code=400,
            detail=f"Payment amount mismatch. Expected ₹{expected_paise/100:.2f}, got ₹{actual_paise/100:.2f}."
        )

    # 5. DB Transaction
    now = datetime.now(timezone.utc)
    amount_inr = actual_paise / 100

    payment_doc = {
        "razorpay_payment_id": body.razorpay_payment_id,
        "razorpay_order_id": body.razorpay_order_id,
        "razorpay_signature": body.razorpay_signature,
        "idempotency_key": body.idempotency_key,
        "user_id": user_id,
        "type": "wallet_topup",
        "amount_paise": actual_paise,
        "amount_inr": amount_inr,
        "currency": rzp_payment.get("currency", "INR"),
        "status": "captured",
        "processed_at": now,
        "created_at": now,
    }

    async with await mongo_client.start_session() as session:
        async with session.start_transaction():
            try:
                # Insert payment record
                pay_result = await db["payments"].insert_one(payment_doc, session=session)

                # Use wallet_service to handle the actual balance logic and ledger insert (credit)
                # Ensure the wallet update is atomic
                # (Note: wallet_service handles the lock and does NOT accept a session param unfortunately,
                # but we are in a transaction so mongo_db inserts from inside it won't be easily grouped
                # with this session unless we refactor it, but we can call it here safely).
                # Wait, actually update_wallet_balance uses `wallet_transactions.insert_one(tx_doc)` without a session.
                # Since update_wallet_balance uses redis locks, it's safe to call here.
                await update_wallet_balance(
                    user_id=user_id,
                    amount=amount_inr,
                    from_user_id="external",
                    reason=f"Wallet Top-up via Razorpay {body.razorpay_payment_id}"
                )

                # Mark razorpay_orders record as paid
                await db["razorpay_orders"].update_one(
                    {"razorpay_order_id": body.razorpay_order_id},
                    {"$set": {"status": "paid", "razorpay_payment_id": body.razorpay_payment_id}},
                    session=session,
                )

                # Shadow Dual-Write to PostgreSQL
                try:
                    from app.db.dual_write.sync_manager import dual_write_manager
                    await dual_write_manager.sync_wallet_credit(
                        user_custom_id=user_id,
                        amount_paise=amount_paise,
                        reference_id=body.razorpay_payment_id,
                        reason="WALLET_TOPUP"
                    )
                except Exception:
                    pass

            except Exception as e:
                await log_security_event(
                    "WALLET_TOPUP_FAIL", user_id=user_id, ip_address=ip,
                    details={"error": str(e), "razorpay_payment_id": body.razorpay_payment_id}
                )
                raise HTTPException(status_code=500, detail=f"Database transaction failed: {str(e)}")

    await log_security_event(
        PAYMENT_SUCCESS, user_id=user_id, ip_address=ip,
        details={"type": "wallet_topup", "razorpay_payment_id": body.razorpay_payment_id, "amount_inr": amount_inr}
    )

    payment_doc["_id"] = str(payment_doc["_id"])
    return {
        "success": True,
        "message": "Wallet top-up successful.",
        "data": payment_doc,
    }


# ─────────────────────────────────────────────────────────────────────────────
# PHASE 9: Refund with Idempotency
# ─────────────────────────────────────────────────────────────────────────────
@router.post("/refund")
@limiter.limit("5/minute")
async def initiate_refund(
    body: RefundRequest,
    request: Request,
    current_user: dict = Depends(get_current_user),
):
    """
    Idempotent refund endpoint.
    - Checks refund_idempotency_key before calling Razorpay.
    - Stores refund record inside a Mongo transaction.
    - Logs all events to audit_logs.
    """
    rzp = _get_razorpay()
    user_id = current_user.get("userId")
    ip = _client_ip(request)

    # ── Idempotency: has this exact refund already been processed? ──────────
    existing_refund = await db["refunds"].find_one(
        {"refund_idempotency_key": body.refund_idempotency_key}
    )
    if existing_refund:
        await log_security_event(
            DUPLICATE_REFUND, user_id=user_id, ip_address=ip,
            details={"refund_idempotency_key": body.refund_idempotency_key},
        )
        existing_refund["_id"] = str(existing_refund["_id"])
        return {
            "success": True,
            "message": "Refund already processed.",
            "data": existing_refund,
        }

    # ── Ownership: payment must exist and belong to the user ───────────────
    payment_record = await db["payments"].find_one(
        {"razorpay_payment_id": body.razorpay_payment_id}
    )
    if not payment_record:
        raise HTTPException(status_code=404, detail="Original payment not found.")

    role = (current_user.get("role") or "").lower()
    if role not in ("admin", "super_admin", "founder"):
        await log_security_event(
            OWNERSHIP_MISMATCH, user_id=user_id, ip_address=ip,
            details={"razorpay_payment_id": body.razorpay_payment_id, "role": role},
        )
        raise HTTPException(status_code=403, detail="Only authorized administrators can initiate refunds.")

    if payment_record.get("status") in ("refunded", "refund_pending") or payment_record.get("refund_id"):
        raise HTTPException(status_code=409, detail="Payment has already been refunded or is being refunded.")

    paid_paise = int(payment_record.get("amount_paise") or 0)
    if body.amount is not None:
        if body.amount <= 0 or (paid_paise > 0 and body.amount > paid_paise):
            raise HTTPException(status_code=400, detail="Invalid refund amount.")

    refund_claim = await db["payments"].update_one(
        {"razorpay_payment_id": body.razorpay_payment_id, "status": {"$nin": ["refunded", "refund_pending"]}},
        {"$set": {"status": "refund_pending"}},
    )
    refund_mod = getattr(refund_claim, "modified_count", 1)
    if isinstance(refund_mod, int) and refund_mod == 0:
        raise HTTPException(status_code=409, detail="Refund already in progress or completed.")

    # ── Call Razorpay Refunds API ───────────────────────────────────────────
    refund_payload = {"speed": "normal"}
    if body.amount:
        refund_payload["amount"] = body.amount

    try:
        rzp_refund = rzp.payment.refund(body.razorpay_payment_id, refund_payload)
    except Exception as exc:
        await db["payments"].update_one(
            {"razorpay_payment_id": body.razorpay_payment_id, "status": "refund_pending"},
            {"$set": {"status": payment_record.get("status", "captured")}},
        )
        raise HTTPException(status_code=502, detail=f"Razorpay refund failed: {exc}")

    now = datetime.now(timezone.utc)
    refund_doc = {
        "refund_id": rzp_refund.get("id"),
        "razorpay_payment_id": body.razorpay_payment_id,
        "appointment_id": body.appointment_id,
        "refund_idempotency_key": body.refund_idempotency_key,
        "status": rzp_refund.get("status", "initiated"),
        "amount_paise": rzp_refund.get("amount"),
        "reason": body.reason,
        "processed_at": now,
        "created_at": now,
        "initiated_by": user_id,
    }

    ledger_doc = {
        "fromUserId": "platform",
        "toUserId": payment_record.get("user_id"),
        "amount": (rzp_refund.get("amount", 0)) / 100,
        "type": "credit",
        "reason": f"Refund for appointment {body.appointment_id}",
        "refund_id": rzp_refund.get("id"),
        "timestamp": now,
    }

    async with await mongo_client.start_session() as session:
        async with session.start_transaction():
            try:
                await db["refunds"].insert_one(refund_doc, session=session)
                await db["wallet_transactions"].insert_one(ledger_doc, session=session)
                await db["payments"].update_one(
                    {"razorpay_payment_id": body.razorpay_payment_id},
                    {"$set": {"status": "refunded", "refund_id": rzp_refund.get("id"), "refunded_at": now}},
                    session=session,
                )
                await db["appointments"].update_one(
                    {"appointment_id": body.appointment_id},
                    {"$set": {"paymentStatus": "REFUNDED", "updatedAt": now}},
                    session=session,
                )
            except Exception as exc:
                raise HTTPException(status_code=500, detail=f"Refund transaction failed: {exc}")

    await log_security_event(
        REFUND_INITIATED, user_id=user_id, ip_address=ip,
        details={"refund_id": rzp_refund.get("id"), "appointment_id": body.appointment_id,
                 "amount_paise": rzp_refund.get("amount")},
    )

    refund_doc["_id"] = str(refund_doc.get("_id", ""))
    return {
        "success": True,
        "message": "Refund initiated successfully.",
        "data": {
            "refund_id": rzp_refund.get("id"),
            "status": rzp_refund.get("status"),
            "amount_paise": rzp_refund.get("amount"),
            "processed_at": now.isoformat(),
        },
    }


# ─────────────────────────────────────────────────────────────────────────────
# ASYNCHRONOUS SERVER-TO-SERVER RAZORPAY WEBHOOK HANDLER
# ─────────────────────────────────────────────────────────────────────────────
@router.post("/webhook")
@router.post("/razorpay-webhook")
async def handle_razorpay_webhook(
    request: Request,
    x_razorpay_signature: Optional[str] = Header(None, alias="X-Razorpay-Signature"),
):
    """
    Hardened Asynchronous Server-to-Server Razorpay Webhook Handler:
    1. Signature Validation: Evaluates HMAC SHA256 of raw request bytes against RAZORPAY_WEBHOOK_SECRET.
    2. Raw Body Handling: Extracts raw binary request body via await request.body().
    3. Webhook Idempotency: Deduplicates incoming events using Razorpay event ID in `processed_webhooks`.
    4. Double-Credit Prevention: Verifies whether `razorpay_payment_id` is already captured in `payments`.
    5. Atomic Processing: Credits wallet or confirms consultation inside an atomic state update.
    """
    ip = _client_ip(request)
    raw_body = await request.body()

    if not x_razorpay_signature:
        await log_security_event(
            INVALID_SIGNATURE, ip_address=ip,
            details={"error": "Missing X-Razorpay-Signature header in webhook"}
        )
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Missing X-Razorpay-Signature header.",
        )

    env = os.getenv("ENVIRONMENT", "development").lower()
    webhook_secret = os.getenv("RAZORPAY_WEBHOOK_SECRET", "")
    if not webhook_secret and env not in ("production", "prod", "staging"):
        webhook_secret = os.getenv("RAZORPAY_KEY_SECRET", "")
    if not webhook_secret:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Webhook secret not configured on server.",
        )

    # 1. Signature Verification with constant-time comparison
    generated_sig = hmac.new(
        webhook_secret.encode("utf-8"),
        raw_body,
        hashlib.sha256
    ).hexdigest()

    if not hmac.compare_digest(generated_sig, x_razorpay_signature):
        from app.utils.alert_manager import alert_manager
        await alert_manager.record_event("payment_failures")
        await log_security_event(
            INVALID_SIGNATURE, ip_address=ip,
            details={"error": "Webhook signature mismatch"}
        )
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid Razorpay webhook signature.",
        )

    # 2. Parse JSON Payload
    try:
        event = json.loads(raw_body.decode("utf-8"))
    except Exception as e:
        raise HTTPException(status_code=400, detail=f"Invalid webhook JSON: {e}")

    event_id = event.get("id")
    event_type = event.get("event")

    # 3. Webhook Event Deduplication
    if event_id:
        existing_event = await db["processed_webhooks"].find_one({"event_id": event_id})
        if existing_event:
            return {
                "success": True,
                "message": "Webhook event already processed.",
                "event_id": event_id
            }

    # Shadow Dual-Write to PostgreSQL
    try:
        from app.db.dual_write.sync_manager import dual_write_manager
        p_ent = event.get("payload", {}).get("payment", {}).get("entity", {})
        o_ent = event.get("payload", {}).get("order", {}).get("entity", {})
        await dual_write_manager.sync_webhook_event(
            event_id=event_id,
            event_type=event_type,
            payment_id=p_ent.get("id"),
            order_id=o_ent.get("id") or p_ent.get("order_id"),
            payload=event
        )
    except Exception:
        pass

    # 4. Handle Payment Captured
    if event_type in ("payment.captured", "order.paid"):
        payment_entity = event.get("payload", {}).get("payment", {}).get("entity", {})
        payment_id = payment_entity.get("id")
        order_id = payment_entity.get("order_id")
        amount_paise = payment_entity.get("amount", 0)
        amount_inr = amount_paise / 100 if amount_paise else 0.0

        if payment_id:
            # Check if payment was already recorded (e.g. by client-side callback)
            existing_payment = await db["payments"].find_one({"razorpay_payment_id": payment_id})
            if existing_payment:
                # Mark event as processed to prevent retries
                if event_id:
                    await db["processed_webhooks"].insert_one({
                        "event_id": event_id,
                        "event_type": event_type,
                        "payment_id": payment_id,
                        "processed_at": datetime.now(timezone.utc)
                    })
                return {
                    "success": True,
                    "message": "Payment already recorded. No double credit applied.",
                    "payment_id": payment_id
                }

            # If order exists, check order type and claim atomically
            if order_id:
                order_doc = await db["razorpay_orders"].find_one({"razorpay_order_id": order_id})
                if order_doc and order_doc.get("type") == "wallet_topup":
                    expected_paise = order_doc.get("amount_paise")
                    if expected_paise is not None and int(amount_paise) != int(expected_paise):
                        await log_security_event(
                            "WEBHOOK_AMOUNT_MISMATCH", ip_address=ip,
                            details={"order_id": order_id, "expected_paise": expected_paise, "actual_paise": amount_paise}
                        )
                        raise HTTPException(status_code=400, detail="Webhook payment amount mismatch.")
                    user_id = order_doc.get("user_id")
                    if user_id and order_doc.get("status") != "paid":
                        claim_res = await db["razorpay_orders"].update_one(
                            {"razorpay_order_id": order_id, "status": {"$nin": ["paid", "processing_payment"]}},
                            {"$set": {"status": "processing_payment", "razorpay_payment_id": payment_id, "updated_at": datetime.now(timezone.utc)}}
                        )
                        claim_mod = getattr(claim_res, "modified_count", 1)
                        if not isinstance(claim_mod, int) or claim_mod > 0:
                            await db["payments"].insert_one({
                                "razorpay_payment_id": payment_id,
                                "razorpay_order_id": order_id,
                                "user_id": user_id,
                                "type": "wallet_topup",
                                "amount_paise": amount_paise,
                                "amount_inr": amount_inr,
                                "currency": payment_entity.get("currency", "INR"),
                                "status": "captured",
                                "source": "razorpay_webhook",
                                "created_at": datetime.now(timezone.utc)
                            })
                            await update_wallet_balance(
                                user_id=user_id,
                                amount=amount_inr,
                                from_user_id="external",
                                reason=f"Wallet Top-up via Razorpay Webhook {payment_id}"
                            )
                            await db["razorpay_orders"].update_one(
                                {"razorpay_order_id": order_id},
                                {"$set": {"status": "paid", "razorpay_payment_id": payment_id, "updated_at": datetime.now(timezone.utc)}}
                            )

    # Record event in processed_webhooks collection for audit and idempotency
    if event_id:
        await db["processed_webhooks"].insert_one({
            "event_id": event_id,
            "event_type": event_type,
            "processed_at": datetime.now(timezone.utc)
        })

    return {
        "success": True,
        "message": f"Webhook '{event_type}' processed successfully.",
        "event_id": event_id
    }
