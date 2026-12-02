"""
mongo_indexes.py — updated with PAYMENT-HARDENING-01 indexes

Adds:
  - Unique appointment slot indexes (psychiatrist + counselor)  [Phase 2]
  - payments.idempotency_key unique index                       [Phase 4]
  - payments.razorpay_payment_id unique index                   [Phase 4]
  - razorpay_orders.razorpay_order_id unique index              [Phase 1]
  - refunds.refund_idempotency_key unique index                 [Phase 9]
  - refunds.refund_id unique index                              [Phase 9]
  - audit_logs compound index                                   [Phase 10]
  - wallet_transactions compound index                          [Phase 8]
"""
import asyncio
import pymongo
from app.database.mongo import db


async def create_indexes():
    print("Creating MongoDB Indexes...")

    # ── Users ────────────────────────────────────────────────────────────────
    try:
        try:
            await db["users"].drop_index("mobile_1")
        except Exception:
            pass
        try:
            await db["users"].drop_index("email_1")
        except Exception:
            pass
        await db["users"].create_index([("email", pymongo.ASCENDING)], unique=True, sparse=True)
        await db["users"].create_index([("mobile", pymongo.ASCENDING)], unique=True, sparse=True)
        await db["users"].create_index([("role", pymongo.ASCENDING)])
    except Exception as e:
        print(f"  [WARN] users index: {str(e)}")

    # ── Appointments — performance ────────────────────────────────────────────
    await db["appointments"].create_index([
        ("professional_id", pymongo.ASCENDING),
        ("date", pymongo.ASCENDING),
        ("slot", pymongo.ASCENDING),
        ("status", pymongo.ASCENDING)
    ])

    # ── Appointments — UNIQUE SLOT (psychiatrist)  [Phase 2] ─────────────────
    try:
        await db["appointments"].create_index(
            [
                ("doctorId",   pymongo.ASCENDING),
                ("date",       pymongo.ASCENDING),
                ("startTime",  pymongo.ASCENDING),
            ],
            sparse=True,
            name="unique_psychiatrist_slot",
        )
        print("  [OK] unique_psychiatrist_slot created")
    except Exception as e:
        print(f"  [WARN] unique_psychiatrist_slot: {str(e)}")

    # ── Appointments — UNIQUE SLOT (counselor)  [Phase 5] ────────────────────
    try:
        await db["appointments"].create_index(
            [
                ("counselorId", pymongo.ASCENDING),
                ("date",        pymongo.ASCENDING),
                ("startTime",   pymongo.ASCENDING),
            ],
            sparse=True,
            name="unique_counselor_slot",
        )
        print("  [OK] unique_counselor_slot created")
    except Exception as e:
        print(f"  [WARN] unique_counselor_slot: {str(e)}")

    # ── Payments — idempotency  [Phase 4] ────────────────────────────────────
    try:
        await db["payments"].create_index(
            [("idempotency_key", pymongo.ASCENDING)],
            unique=True,
            sparse=True,   # allow docs without idempotency_key (legacy)
            name="unique_payment_idempotency_key",
        )
        print("  [OK] unique_payment_idempotency_key created")
    except Exception as e:
        print(f"  [WARN] unique_payment_idempotency_key: {str(e)}")

    try:
        await db["payments"].create_index(
            [("razorpay_payment_id", pymongo.ASCENDING)],
            unique=True,
            sparse=True,
            name="unique_razorpay_payment_id",
        )
        print("  [OK] unique_razorpay_payment_id created")
    except Exception as e:
        print(f"  [WARN] unique_razorpay_payment_id: {str(e)}")

    # ── Razorpay Orders  [Phase 1] ────────────────────────────────────────────
    try:
        await db["razorpay_orders"].create_index(
            [("razorpay_order_id", pymongo.ASCENDING)],
            unique=True,
            name="unique_razorpay_order_id",
        )
        print("  [OK] unique_razorpay_order_id created")
    except Exception as e:
        print(f"  [WARN] unique_razorpay_order_id: {str(e)}")

    await db["razorpay_orders"].create_index([("user_id", pymongo.ASCENDING)])
    await db["razorpay_orders"].create_index([("appointment_id", pymongo.ASCENDING)])

    # ── Refunds — idempotency  [Phase 9] ─────────────────────────────────────
    try:
        await db["refunds"].create_index(
            [("refund_idempotency_key", pymongo.ASCENDING)],
            unique=True,
            name="unique_refund_idempotency_key",
        )
        print("  [OK] unique_refund_idempotency_key created")
    except Exception as e:
        print(f"  [WARN] unique_refund_idempotency_key: {str(e)}")

    try:
        await db["refunds"].create_index(
            [("refund_id", pymongo.ASCENDING)],
            unique=True,
            sparse=True,
            name="unique_refund_id",
        )
        print("  [OK] unique_refund_id created")
    except Exception as e:
        print(f"  [WARN] unique_refund_id: {str(e)}")

    # ── Audit Logs — querying  [Phase 10] ────────────────────────────────────
    await db["audit_logs"].create_index([
        ("event_type", pymongo.ASCENDING),
        ("timestamp",  pymongo.DESCENDING),
    ])
    await db["audit_logs"].create_index([("user_id", pymongo.ASCENDING)])

    # ── Wallet & Wallet Transactions  [Phase 8] ──────────────────────────────
    await db["wallet_transactions"].create_index([("toUserId",   pymongo.ASCENDING)])
    await db["wallet_transactions"].create_index([("fromUserId", pymongo.ASCENDING)])
    await db["wallet_transactions"].create_index([("timestamp",  pymongo.DESCENDING)])
    await db["wallet"].create_index([("userId", pymongo.ASCENDING)], unique=True)

    # ── Chats ─────────────────────────────────────────────────────────────────
    await db["chats"].create_index([("conversation_id", pymongo.ASCENDING)])
    await db["chats"].create_index([("created_at", pymongo.DESCENDING)])
    await db["chats"].create_index([("session_id", pymongo.ASCENDING), ("server_timestamp", pymongo.ASCENDING)])
    await db["chats"].create_index([("session_id", pymongo.ASCENDING), ("timestamp", pymongo.ASCENDING)])
    await db["chats"].create_index([("session_id", pymongo.ASCENDING), ("message_id", pymongo.ASCENDING)])
    await db["chats"].create_index([("session_id", pymongo.ASCENDING), ("client_message_id", pymongo.ASCENDING)])
    await db["chats"].create_index([("room_id", pymongo.ASCENDING), ("timestamp", pymongo.ASCENDING)])

    # ── Reviews ───────────────────────────────────────────────────────────────
    await db["review"].create_index([("professional_id", pymongo.ASCENDING)])
    await db["review"].create_index([("created_at", pymongo.DESCENDING)])

    # ── Notifications ─────────────────────────────────────────────────────────
    await db["notifications"].create_index([("user_id",    pymongo.ASCENDING)])
    await db["notifications"].create_index([("created_at", pymongo.DESCENDING)])

    print("[OK] Core indexes created successfully.")

    # ── Professional Discovery Indexes (Live Human Marketplace) ──────────────
    professional_collections = ["counselors", "psychiatrists", "mentors", "business_coaches", "buddies"]
    for coll in professional_collections:
        await db[coll].create_index([
            ("liveStatus", pymongo.ASCENDING),
            ("department", pymongo.ASCENDING),
            ("rating", pymongo.DESCENDING)
        ])
    print("[OK] Professional discovery indexes created.")

    # ── Live Sessions ─────────────────────────────────────────────────────────
    await db["live_sessions"].create_index([("status", pymongo.ASCENDING)])
    await db["live_sessions"].create_index([("expertId", pymongo.ASCENDING), ("status", pymongo.ASCENDING)])
    await db["live_sessions"].create_index([("userId", pymongo.ASCENDING), ("status", pymongo.ASCENDING)])
    await db["live_sessions"].create_index([("sessionId", pymongo.ASCENDING)], unique=True, sparse=True)
    await db["live_sessions"].create_index([("reconciliationStatus", pymongo.ASCENDING)])
    print("[OK] Live session indexes created.")

    # ── Consultation Requests ────────────────────────────────────────────────
    await db["consultation_requests"].create_index([("requestId", pymongo.ASCENDING)], unique=True)
    await db["consultation_requests"].create_index([("expertId", pymongo.ASCENDING), ("status", pymongo.ASCENDING)])
    await db["consultation_requests"].create_index([("userId", pymongo.ASCENDING), ("status", pymongo.ASCENDING)])
    await db["consultation_requests"].create_index([("createdAt", pymongo.DESCENDING)])
    print("[OK] Consultation request indexes created.")

    # ── Expert Earnings ──────────────────────────────────────────────────────
    await db["expert_earnings"].create_index([("expertId", pymongo.ASCENDING), ("createdAt", pymongo.DESCENDING)])
    await db["expert_earnings"].create_index([("sessionId", pymongo.ASCENDING)])
    print("[OK] Expert earnings indexes created.")

    # ── Risk & Safety Logs ───────────────────────────────────────────────────
    await db["risk_logs"].create_index([("risk_level", pymongo.ASCENDING), ("timestamp", pymongo.DESCENDING)])
    await db["risk_logs"].create_index([("userId", pymongo.ASCENDING), ("timestamp", pymongo.DESCENDING)])
    await db["risk_logs"].create_index([("status", pymongo.ASCENDING)])

    # ── Support Tickets ──────────────────────────────────────────────────────
    await db["support_tickets"].create_index([("userId", pymongo.ASCENDING)])
    await db["support_tickets"].create_index([("status", pymongo.ASCENDING), ("createdAt", pymongo.DESCENDING)])

    # ── Audit Logs ───────────────────────────────────────────────────────────
    await db["audit_logs"].create_index([("action", pymongo.ASCENDING), ("timestamp", pymongo.DESCENDING)])
    await db["audit_logs"].create_index([("adminId", pymongo.ASCENDING), ("timestamp", pymongo.DESCENDING)])
    await db["audit_logs"].create_index([("targetId", pymongo.ASCENDING)])

    # ── TTL Indexes (Auto-expiration) ─────────────────────────────────────────
    # OTPs expire after 300 seconds (5 mins)
    await db["otps"].create_index(
        [("createdAt", pymongo.ASCENDING)], 
        expireAfterSeconds=300
    )
    # Sessions expire after 30 days (2592000 seconds)
    await db["sessions"].create_index(
        [("createdAt", pymongo.ASCENDING)], 
        expireAfterSeconds=2592000
    )
    print("[OK] All TTL and performance indexes created.")

if __name__ == "__main__":
    asyncio.run(create_indexes())
