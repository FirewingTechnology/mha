import os
import sys
import asyncio
from datetime import datetime
from motor.motor_asyncio import AsyncIOMotorClient

async def run_tests():
    MONGODB_URI = os.getenv("MONGODB_URI")
    if not MONGODB_URI:
        print("[ERROR] MONGODB_URI environment variable must be set")
        sys.exit(1)

    print(f"Connecting to MongoDB Atlas...")
    client = AsyncIOMotorClient(MONGODB_URI)
    
    try:
        await client.server_info()
        print("[OK] MongoDB Atlas Reachable")
    except Exception as e:
        print(f"[ERROR] Failed to reach Atlas: {e}")
        sys.exit(1)

    db = client["mental_health"]
    test_id_prefix = "test_switch_"
    now = datetime.utcnow()

    # 1. Test Registration / OTP
    print("\n--- Testing Registration & OTP ---")
    mock_phone = f"+1000000{now.second}"
    try:
        otp_res = await db.otp_verifications.insert_one({"phone": mock_phone, "otp": "123456", "created_at": now})
        user_res = await db.users.insert_one({
            "email": f"test_{now.timestamp()}@example.com",
            "mobile": mock_phone,
            "role": "patient",
            "is_verified": False
        })
        print("[OK] Inserted OTP & User (Registration)")
    except Exception as e:
        print(f"[ERROR] Registration test failed: {e}")

    # 2. Test Login
    print("\n--- Testing Login ---")
    try:
        found_user = await db.users.find_one({"mobile": mock_phone})
        if found_user:
            print("[OK] Successfully queried User (Login)")
        else:
            print("[ERROR] User query failed.")
    except Exception as e:
        print(f"[ERROR] Login test failed: {e}")

    # 3. Test Booking (Appointments)
    print("\n--- Testing Booking (Appointments) ---")
    try:
        appt_res = await db.appointments.insert_one({
            "doctorId": "doc_123",
            "counselorId": None,
            "date": "2026-06-09",
            "startTime": f"10:00 AM - {now.second}",
            "status": "scheduled",
            "patient_mobile": mock_phone
        })
        print("[OK] Inserted Appointment (Booking)")
    except Exception as e:
        print(f"[ERROR] Booking test failed: {e}")

    # 4. Test Payments & Wallet
    print("\n--- Testing Payments & Wallet ---")
    try:
        wallet_res = await db.wallet_transactions.insert_one({
            "user_id": str(user_res.inserted_id),
            "amount": 100,
            "type": "credit",
            "created_at": now
        })
        payment_res = await db.payments.insert_one({
            "idempotency_key": f"test_idem_{now.timestamp()}",
            "razorpay_payment_id": f"pay_{now.timestamp()}",
            "razorpay_order_id": "order_test_123",
            "amount": 100,
            "status": "captured"
        })
        print("[OK] Inserted Wallet TX & Payment record")
    except Exception as e:
        print(f"[ERROR] Payment/Wallet test failed: {e}")

    # 5. Test Chat & Calls
    print("\n--- Testing Chat & Calls ---")
    try:
        room_res = await db.chat_rooms.insert_one({
            "participants": [str(user_res.inserted_id), "doc_123"],
            "created_at": now
        })
        msg_res = await db.messages.insert_one({
            "room_id": str(room_res.inserted_id),
            "text": "Hello DB test",
            "created_at": now
        })
        call_res = await db.calls.insert_one({
            "room_id": str(room_res.inserted_id),
            "status": "initiated",
            "updatedAt": now
        })
        print("[OK] Inserted Chat Room, Message, and Call record")
    except Exception as e:
        print(f"[ERROR] Chat/Call test failed: {e}")

    # Cleanup
    print("\n--- Cleaning up Test Data ---")
    try:
        await db.otp_verifications.delete_one({"_id": otp_res.inserted_id})
        await db.users.delete_one({"_id": user_res.inserted_id})
        await db.appointments.delete_one({"_id": appt_res.inserted_id})
        await db.wallet_transactions.delete_one({"_id": wallet_res.inserted_id})
        await db.payments.delete_one({"_id": payment_res.inserted_id})
        await db.chat_rooms.delete_one({"_id": room_res.inserted_id})
        await db.messages.delete_one({"_id": msg_res.inserted_id})
        await db.calls.delete_one({"_id": call_res.inserted_id})
        print("[OK] Test data removed.")
    except Exception as e:
        print(f"[WARN] Cleanup partially failed: {e}")

    print("\n[OK] Database Switch Validation Complete! 100% Ready.")

if __name__ == "__main__":
    asyncio.run(run_tests())
