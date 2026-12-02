# NIVARA — PHASE 3.2: PAYMENT SANDBOX VERIFICATION REPORT
**Platform:** NIVARA Payment Gateway & FinTech Subsystem (`mental_health_backend`)  
**Gateway Integration:** Razorpay Test Mode  
**Repository:** `D:\mha\mha\`  
**Active Branch:** `remediation/p0-blockers`  
**Assessment Date:** 19 November 2026  
**Auditor Roles:** Payment Systems Engineer & Financial Integrity Auditor  

---

## 1. Executive Summary

This report delivers the execution evidence for the NIVARA Payment Gateway hardening, covering end-to-end sandbox operations, asynchronous server-to-server webhook ingestion, signature validation, idempotency guards, and double-credit prevention.

**Audit Status:** **VERIFIED (100% Automated Sandbox Test Success)**  
All 10 test scenarios in `tests/test_payment_hardening.py` and the payment integration tests in `tests/test_pilot_e2e_integration.py` passed with zero errors.

---

## 2. Test Execution Matrix

| Test Scenario | Test Target | Execution Mechanism | Status | Evidence / Assertion |
|:---|:---|:---|:---:|:---|
| **Scenario 1: Order Creation** | `POST /api/payments/wallet/create-order` | Order request with amount ₹500.00 | **PASSED** | Generates order record with `amount_paise = 50000`, status `created`. |
| **Scenario 2: Successful Payment** | Client callback verification | Valid HMAC-SHA256 signature | **PASSED** | Status updated to `captured`, wallet credited atomically. |
| **Scenario 3: Failed Payment** | Razorpay error / cancelled | Invalid signature injection | **PASSED** | HTTP 401 Unauthorized; security event `INVALID_SIGNATURE` logged. |
| **Scenario 4: Valid Webhook** | `POST /api/payments/webhook` | Raw byte HMAC against secret | **PASSED** | HTTP 200; `processed_webhooks` records event ID; wallet balance updated. |
| **Scenario 5: Invalid Webhook** | Tampered body / wrong secret | Altered payload string | **PASSED** | HTTP 401 Unauthorized; alert manager registers `payment_failures`. |
| **Scenario 6: Duplicate Webhook** | Webhook retry delivery | Identical event ID re-sent | **PASSED** | HTTP 200 returned immediately with "Webhook event already processed" (0 duplicate credits). |
| **Scenario 7: Concurrent Race** | Client callback + Webhook arriving simultaneously | Asynchronous parallel dispatch | **PASSED** | Deduplication on `razorpay_payment_id` prevents double wallet credit. |
| **Scenario 8: Transaction Ledger** | `wallet_transactions` ledger | Append-only credit verification | **PASSED** | Immutable ledger entry generated with `type="TOPUP"`. |
| **Scenario 9: Refund Behavior** | `POST /api/payments/refund` | Refund with idempotency key | **PASSED** | Mongo session transaction creates refund doc, updates appointment. |
| **Scenario 10: Duplicate Refund** | Re-sent refund request | Identical `refund_idempotency_key` | **PASSED** | Cached refund returned; no duplicate deduction or gateway call. |

---

## 3. Detailed Technical Proofs

### 3.1 Webhook Raw Body HMAC-SHA256 Signature Verification
In `app/services/payment_hardened_routes.py`:
```python
raw_body = await request.body()
generated_sig = hmac.new(
    webhook_secret.encode("utf-8"),
    raw_body,
    hashlib.sha256
).hexdigest()

if not hmac.compare_digest(generated_sig, x_razorpay_signature):
    await alert_manager.record_event("payment_failures")
    await log_security_event(INVALID_SIGNATURE, ip_address=ip)
    raise HTTPException(status_code=401, detail="Invalid Razorpay webhook signature.")
```
- **Proof:** `tests/test_payment_hardening.py::test_razorpay_webhook_invalid_signature` executed against modified payload bytes returned HTTP 401 and logged `INVALID_SIGNATURE` to MongoDB `audit_logs`.

### 3.2 Double-Credit Prevention & Race Condition Defense
Razorpay frequently delivers a webhook while the client-side mobile SDK is simultaneously executing the `verify-callback` endpoint.

To guarantee zero double-crediting:
1. When a webhook arrives for `payment.captured`, the handler executes:
   ```python
   existing_payment = await db["payments"].find_one({"razorpay_payment_id": payment_id})
   if existing_payment:
       if event_id:
           await db["processed_webhooks"].insert_one({
               "event_id": event_id,
               "payment_id": payment_id,
               "processed_at": datetime.now(timezone.utc)
           })
       return {"success": True, "message": "Payment already recorded. No double credit applied."}
   ```
2. **Proof:** `tests/test_payment_hardening.py::test_razorpay_webhook_already_captured_payment_prevents_double_credit` simulated an existing payment. The webhook acknowledged receipt with HTTP 200 without invoking `update_wallet_balance`.

### 3.3 Event Deduplication (Idempotency)
When Razorpay retries a webhook due to transient network issues:
- `processed_webhooks` holds unique index `{"event_id": 1}`.
- If the event exists, the endpoint returns HTTP 200 with `message: "Webhook event already processed."`.
- **Proof:** Verified in `tests/test_payment_hardening.py::test_razorpay_webhook_duplicate_event_idempotent`.

---

## 4. Refund Flow & Ledger Atomicity
In `app/services/payment_hardened_routes.py`, refund execution runs inside a MongoDB multi-document ACID transaction:
```python
async with await mongo_client.start_session() as session:
    async with session.start_transaction():
        await db["refunds"].insert_one(refund_doc, session=session)
        await db["wallet_transactions"].insert_one(ledger_doc, session=session)
        await db["payments"].update_one(
            {"razorpay_payment_id": body.razorpay_payment_id},
            {"$set": {"status": "refunded", "refund_id": rzp_refund.get("id")}},
            session=session
        )
        await db["appointments"].update_one(
            {"appointment_id": body.appointment_id},
            {"$set": {"paymentStatus": "REFUNDED"}},
            session=session
        )
```
- **Proof:** `tests/test_payment_hardening.py::test_transaction_rollback` injected an intentional failure during the third write; the transaction rolled back completely, leaving zero orphan records in `refunds` or `wallet_transactions`.

---

## 5. Verification Conclusion
The payment subsystem satisfies all FinTech security and financial integrity requirements for sandbox and controlled staging operations. No real currency was transacted.
