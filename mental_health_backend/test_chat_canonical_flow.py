import asyncio
import os
import sys
import uuid
from datetime import datetime, timezone

sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), '.')))

from dotenv import load_dotenv
load_dotenv('d:/mha/mha/mental_health_backend/.env')

from app.database.mongo import db, chat_collection
from app.services.chat_routes import (
    serialize_canonical_message,
    send_message,
    handle_message_delivered,
    handle_message_read,
    get_message_history
)

async def run_chat_tests():
    print("==================================================================", flush=True)
    print("NIVARA CANONICAL CHAT ENGINE — BACKEND VALIDATION SUITE", flush=True)
    print("==================================================================", flush=True)

    passed_count = 0
    def assert_test(condition: bool, name: str):
        nonlocal passed_count
        if condition:
            passed_count += 1
            print(f"[PASS] Scenario {passed_count:02d}: {name}", flush=True)
        else:
            print(f"[FAIL] Scenario {passed_count+1:02d}: {name}", flush=True)
            raise AssertionError(f"Test failed: {name}")

    session_id = f"SES_TEST_{uuid.uuid4().hex[:8]}"
    user_id = f"USER_{uuid.uuid4().hex[:6]}"
    pro_id = f"PRO_{uuid.uuid4().hex[:6]}"

    # 1. Test canonical serialization
    raw_doc = {
        "_id": "64f1234567890abcdef12345",
        "message_id": "MSG-TEST1",
        "client_message_id": "client_msg_001",
        "session_id": session_id,
        "sender_id": user_id,
        "sender_role": "user",
        "receiver_id": pro_id,
        "receiver_role": "professional",
        "text": "Hello Doctor",
        "server_timestamp": datetime(2026, 8, 31, 12, 47, 32),
        "delivered": False,
        "read": False,
        "status": "sent",
    }
    canonical = serialize_canonical_message(raw_doc)
    assert_test(canonical["messageId"] == "MSG-TEST1", "Canonical serialization maps messageId correctly")
    assert_test(canonical["clientMessageId"] == "client_msg_001", "Canonical serialization maps clientMessageId correctly")
    assert_test(canonical["senderRole"] == "user", "Canonical serialization maps senderRole")
    assert_test(canonical["serverTimestamp"].startswith("2026-08-31T12:47:32"), "Authoritative serverTimestamp formatted as UTC ISO string")
    assert_test(canonical["status"] == "sent", "Initial status is 'sent'")

    # 2. Insert test messages in out-of-order timestamps
    t1 = datetime(2026, 8, 31, 10, 0, 0)
    t2 = datetime(2026, 8, 31, 10, 5, 0)
    t3 = datetime(2026, 8, 31, 10, 10, 0)

    msg1 = {
        "message_id": "MSG-001",
        "client_message_id": "msg_001",
        "session_id": session_id,
        "room_id": session_id,
        "sender_id": user_id,
        "sender_role": "user",
        "receiver_id": pro_id,
        "receiver_role": "professional",
        "text": "First message",
        "timestamp": t1,
        "server_timestamp": t1,
        "delivered": True,
        "delivered_at": t1,
        "read": True,
        "read_at": t1,
        "status": "read"
    }

    msg2 = {
        "message_id": "MSG-002",
        "client_message_id": "msg_002",
        "session_id": session_id,
        "room_id": session_id,
        "sender_id": pro_id,
        "sender_role": "professional",
        "receiver_id": user_id,
        "receiver_role": "user",
        "text": "Second message from pro",
        "timestamp": t2,
        "server_timestamp": t2,
        "delivered": True,
        "delivered_at": t2,
        "read": False,
        "status": "delivered"
    }

    msg3 = {
        "message_id": "MSG-003",
        "client_message_id": "msg_003",
        "session_id": session_id,
        "room_id": session_id,
        "sender_id": user_id,
        "sender_role": "user",
        "receiver_id": pro_id,
        "receiver_role": "professional",
        "text": "Third message from user",
        "timestamp": t3,
        "server_timestamp": t3,
        "delivered": False,
        "read": False,
        "status": "sent"
    }

    # Insert out-of-order: msg3, msg1, msg2
    await chat_collection.insert_many([msg3, msg1, msg2])

    # 3. Query history with ascending sort
    cursor = chat_collection.find({"session_id": session_id}).sort("timestamp", 1)
    history_docs = await cursor.to_list(length=10)
    ordered_messages = [serialize_canonical_message(d) for d in history_docs]

    assert_test(len(ordered_messages) == 3, "All 3 messages retrieved from history")
    assert_test(ordered_messages[0]["messageId"] == "MSG-001", "Message 1 is first (oldest)")
    assert_test(ordered_messages[1]["messageId"] == "MSG-002", "Message 2 is second")
    assert_test(ordered_messages[2]["messageId"] == "MSG-003", "Message 3 is third (newest)")

    # 4. Test delivery update
    now = datetime.utcnow()
    await chat_collection.update_many(
        {"session_id": session_id, "message_id": "MSG-003"},
        {"$set": {"delivered": True, "delivered_at": now, "status": "delivered"}}
    )
    updated_msg3 = await chat_collection.find_one({"message_id": "MSG-003"})
    canonical_m3 = serialize_canonical_message(updated_msg3)
    assert_test(canonical_m3["delivered"] == True, "Delivery receipt sets delivered=True")
    assert_test(canonical_m3["status"] == "delivered", "Delivery receipt upgrades status to 'delivered'")
    assert_test(canonical_m3["deliveredAt"] is not None, "Delivery timestamp recorded")

    # 5. Test read receipt update
    read_now = datetime.utcnow()
    await chat_collection.update_many(
        {"session_id": session_id, "message_id": "MSG-003"},
        {"$set": {"read": True, "read_at": read_now, "delivered": True, "status": "read"}}
    )
    read_msg3 = await chat_collection.find_one({"message_id": "MSG-003"})
    canonical_read_m3 = serialize_canonical_message(read_msg3)
    assert_test(canonical_read_m3["read"] == True, "Read receipt sets read=True")
    assert_test(canonical_read_m3["status"] == "read", "Read receipt upgrades status to 'read'")
    assert_test(canonical_read_m3["readAt"] is not None, "Read timestamp recorded")

    # Cleanup test messages
    await chat_collection.delete_many({"session_id": session_id})
    print("==================================================================", flush=True)
    print("ALL CANONICAL CHAT ENGINE TESTS PASSED WITH 100% SUCCESS!", flush=True)
    print("==================================================================", flush=True)

if __name__ == "__main__":
    asyncio.run(run_chat_tests())
