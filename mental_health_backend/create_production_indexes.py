import os
import sys
import asyncio
from motor.motor_asyncio import AsyncIOMotorClient
from dotenv import load_dotenv

load_dotenv()

MONGODB_URI = os.getenv("MONGODB_URI")
if not MONGODB_URI:
    print("[ERROR] CRITICAL: MONGODB_URI environment variable is strictly required.")
    sys.exit(1)

client = AsyncIOMotorClient(MONGODB_URI)
db = client["mental_health"]

COLLECTIONS = [
    "users", "patients", "psychiatrists", "counselors", "doctors", "buddies", "mentors", "business_coaches",
    "appointments", "calls", "reviews", "wallet_transactions",
    "payments", "refunds", "notifications", "chat_rooms",
    "messages", "otp_verifications", "refresh_tokens", "audit_logs",
    "live_sessions", "queues",
    "settlements", "commission_rules", "wallet_holds",
    "refund_requests", "expert_followers", "expert_statistics", "pricing_rules",
    "courses", "communities", "posts", "subscriptions", "events",
    "expert_badges", "risk_scores", "recommendations", "session_summaries", "enterprise_sponsors",
    "organizations", "roles", "api_keys", "webhooks", "workflows", "data_snapshots", "exchange_rates"
]

async def setup_database():
    try:
        # Check connection
        await client.server_info()
        print("[OK] Successfully connected to MongoDB Atlas!")
    except Exception as e:
        print("[ERROR] Failed to connect to MongoDB:", str(e))
        sys.exit(1)

    print("\n--- Creating / Verifying Collections ---")
    existing_collections = await db.list_collection_names()
    for coll in COLLECTIONS:
        if coll not in existing_collections:
            await db.create_collection(coll)
            print(f"[OK] Created collection: {coll}")
        else:
            print(f"[OK] Collection exists: {coll}")

    print("\n--- Creating Indexes ---")
    
    try:
        # users: email unique, mobile unique, role
        await db.users.create_index("email", unique=True)
        await db.users.create_index("mobile", unique=True)
        await db.users.create_index("role")
        print("[OK] Created indexes for: users")

        # psychiatrists: email unique, specialization
        await db.psychiatrists.create_index("email", unique=True)
        await db.psychiatrists.create_index("specialization")
        print("[OK] Created indexes for: psychiatrists")

        # counselors: email unique, specialization
        await db.counselors.create_index("email", unique=True)
        await db.counselors.create_index("specialization")
        await db.counselors.create_index([("liveStatus", 1), ("rating", -1)])
        print("[OK] Created indexes for: counselors")
        
        # live_sessions: status, start_time
        await db.live_sessions.create_index([("status", 1), ("startTime", -1)])
        print("[OK] Created indexes for: live_sessions")
        
        # queues: expertId, joinedAt
        await db.queues.create_index([("expertId", 1), ("status", 1)])
        print("[OK] Created indexes for: queues")
        
        # settlements: professionalId, status
        await db.settlements.create_index([("professionalId", 1), ("status", 1)])
        print("[OK] Created indexes for: settlements")

        # expert_statistics: professionalId unique
        await db.expert_statistics.create_index("professionalId", unique=True)
        print("[OK] Created indexes for: expert_statistics")

        # pricing_rules: professionalId, active
        await db.pricing_rules.create_index([("professionalId", 1), ("active", 1)])
        print("[OK] Created indexes for: pricing_rules")

        # courses: expertId, published
        await db.courses.create_index([("expertId", 1), ("published", 1)])
        print("[OK] Created indexes for: courses")
        
        # communities: tags
        await db.communities.create_index("tags")
        print("[OK] Created indexes for: communities")
        
        # session_summaries: sessionId unique
        await db.session_summaries.create_index("sessionId", unique=True)
        print("[OK] Created indexes for: session_summaries")

        # organizations: domain unique
        await db.organizations.create_index("domain", unique=True)
        print("[OK] Created indexes for: organizations")
        
        # api_keys: keyHash unique
        await db.api_keys.create_index("keyHash", unique=True)
        print("[OK] Created indexes for: api_keys")
        
        # exchange_rates: targetCurrency
        await db.exchange_rates.create_index("targetCurrency", unique=True)
        print("[OK] Created indexes for: exchange_rates")




        # appointments: doctorId, counselorId, date, startTime, status
        await db.appointments.create_index("doctorId")
        await db.appointments.create_index("counselorId")
        await db.appointments.create_index("date")
        await db.appointments.create_index("startTime")
        await db.appointments.create_index("status")
        # Unique: doctorId + date + startTime
        await db.appointments.create_index(
            [("doctorId", 1), ("date", 1), ("startTime", 1)],
            unique=True, sparse=True
        )
        # Unique: counselorId + date + startTime
        await db.appointments.create_index(
            [("counselorId", 1), ("date", 1), ("startTime", 1)],
            unique=True, sparse=True
        )
        print("[OK] Created indexes for: appointments")

        # calls: status, updatedAt
        await db.calls.create_index("status")
        await db.calls.create_index("updatedAt")
        print("[OK] Created indexes for: calls")

        # wallet_transactions: user_id, created_at
        await db.wallet_transactions.create_index("user_id")
        await db.wallet_transactions.create_index("created_at")
        print("[OK] Created indexes for: wallet_transactions")

        # payments: idempotency_key unique, razorpay_payment_id unique, razorpay_order_id
        await db.payments.create_index("idempotency_key", unique=True, sparse=True)
        await db.payments.create_index("razorpay_payment_id", unique=True, sparse=True)
        await db.payments.create_index("razorpay_order_id")
        print("[OK] Created indexes for: payments")

        # notifications: user_id, created_at
        await db.notifications.create_index("user_id")
        await db.notifications.create_index("created_at")
        print("[OK] Created indexes for: notifications")

        # messages: room_id, created_at
        await db.messages.create_index("room_id")
        await db.messages.create_index("created_at")
        print("[OK] Created indexes for: messages")

        # reviews: professional_id, created_at
        await db.reviews.create_index("professional_id")
        await db.reviews.create_index("created_at")
        print("[OK] Created indexes for: reviews")

    except Exception as e:
        print(f"[ERROR] Failed to create some indexes: {e}")
        # Note: In a real environment, you might want to handle index already exists with different options error
    
    print("\n[OK] Database Setup Complete!")

if __name__ == "__main__":
    asyncio.run(setup_database())
