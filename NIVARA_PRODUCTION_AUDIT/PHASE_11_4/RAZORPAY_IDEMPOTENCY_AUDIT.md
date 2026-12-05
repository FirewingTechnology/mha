# PHASE 11.4 — RAZORPAY IDEMPOTENCY AUDIT

## 1. Audited Files
- Backend: `app/models/razorpay_schemas.py` (`L53-60`), `app/services/payment_hardened_routes.py` (`L393-525`)
- Flutter: `payments_repository_impl.dart` (`L14-30`), `payments_controller.dart` (`L55-108`), `wallet_repository_impl.dart` (`L63-88`), `chat_detail_screen.dart` (`L586-592`)

## 2. Verification Findings
- **`idempotency_key` Contract**: **VERIFIED**. `PaymentsRepositoryImpl.verifyCallback` (`L24-28`), `PaymentsController._handlePaymentSuccess` (`L97`), and `WalletRepositoryImpl.verifyTopUp` (`L85`) all provide `rzp_{order_id}_{payment_id}`, satisfying `RazorpayWalletCallbackRequest.idempotency_key: str`.
- **Server-Authoritative Order Amount (Integer Paise)**: **VERIFIED**. `create_wallet_razorpay_order` computes integer paise; `PaymentsController.initiateTopup` (`L70`) uses `orderData['amount'] ?? (amount * 100).round()`.
- **Signature Verification**: **VERIFIED** (`payment_hardened_routes.py:468-480` via `hmac.compare_digest` SHA-256).
- **Order Ownership & Atomic Claim**: **VERIFIED** (`L494-511`: checks `order_record.get("user_id") == user_id` and atomically claims `status` `notin ["paid", "processing_payment"]`).
- **Duplicate Callback & Amount Mismatch**: **VERIFIED** (`L482-491` deduplicates on `idempotency_key` or `razorpay_payment_id`; `L514-525` fetches `rzp.payment.fetch` and rejects `actual_paise != expected_paise` with `400`).
- **Quick Top-Up in Chat**: **VERIFIED (Code)** (`chat_detail_screen.dart:588` now invokes `paymentsControllerProvider.notifier.initiateTopup(amt)`).
- **Live SDK Verification**: **NOT EXECUTED** (no real Razorpay transactions; physical device checkout not run).
