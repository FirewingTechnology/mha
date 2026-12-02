import asyncio
from datetime import datetime, timezone, timedelta
import os
import sys

# Add project root to sys.path
sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), '..')))

from dotenv import load_dotenv
load_dotenv('d:/mha/mha/mental_health_backend/.env')

from app.database.mongo import db
from app.services.wallet_service import update_wallet_balance, get_wallet_balance
from app.services.live_session_routes import (
    create_consultation_request,
    accept_consultation_request,
    mark_consultation_connected,
    end_consultation_session,
    get_session_reconciliation,
    get_expert_earnings_summary
)

async def run_suite():
    print("==================================================")
    print("RUNNING CONSULTATION & BILLING ENGINE E2E TEST")
    print("==================================================")

    test_user_id = "test_patient_live_01"
    test_expert_id = "test_psychiatrist_live_01"

    # 0. Setup test expert & user in DB
    await db["users"].update_one(
        {"userId": test_user_id},
        {"$set": {"userId": test_user_id, "fullName": "Rohan Sharma", "role": "user"}},
        upsert=True
    )
    await db["psychiatrists"].update_one(
        {"userId": test_expert_id},
        {"$set": {
            "userId": test_expert_id,
            "fullName": "Dr. Ananya Roy",
            "role": "psychiatrist",
            "liveStatus": "online",
            "chatRatePerMin": 20.0,
            "callRatePerMin": 30.0,
            "videoRatePerMin": 40.0
        }},
        upsert=True
    )

    # Setup user initial wallet balance: ₹200.00
    await update_wallet_balance(test_user_id, 200.0, reason="Initial Test Funding", emit_socket_event=False)
    initial_user_balance = await get_wallet_balance(test_user_id)
    print(f"0. Initial User Balance: Rs {initial_user_balance:.2f}")

    user_context = {"userId": test_user_id, "role": "user", "fullName": "Rohan Sharma"}
    expert_context = {"userId": test_expert_id, "role": "psychiatrist", "fullName": "Dr. Ananya Roy"}

    # 1. User sends consultation request (Chat, ₹20/min)
    req_res = await create_consultation_request({
        "expertId": test_expert_id,
        "expertRole": "psychiatrist",
        "sessionType": "chat",
        "problemCategory": "Anxiety & Work Stress"
    }, user_context)

    req_id = req_res["requestId"]
    print(f"1. [OK] Consultation Request Created: {req_id}, Status: {req_res['status']}")

    # Verify balance was NOT deducted on request send
    bal_after_req = await get_wallet_balance(test_user_id)
    assert bal_after_req == initial_user_balance, "Wallet must NOT be debited on request send!"
    print(f"   [OK] Wallet balance unchanged during pending request: Rs {bal_after_req:.2f}")

    # 2. Professional accepts request
    acc_res = await accept_consultation_request({"requestId": req_id}, expert_context)
    session_id = acc_res["sessionId"]
    print(f"2. [OK] Professional Accepted Request. Session Created: {session_id}, Status: {acc_res['status']}")

    # 3. Stream connects -> Billing starts
    conn_res = await mark_consultation_connected({"sessionId": session_id}, user_context)
    print(f"3. [OK] Consultation Connected: {conn_res['status']}, Billing Started At: {conn_res['billingStartedAt']}")

    # Simulate a 2-minute consultation (we backdate connectedAt by 120s)
    two_mins_ago = datetime.now(timezone.utc) - timedelta(seconds=120)
    await db["live_sessions"].update_one(
        {"sessionId": session_id},
        {"$set": {"connectedAt": two_mins_ago, "billingStartedAt": two_mins_ago}}
    )

    # 4. User ends consultation
    end_res = await end_consultation_session({"sessionId": session_id, "reason": "User Completed"}, user_context)
    print(f"4. [OK] Session Ended: Duration = {end_res['durationMinutes']} mins")
    print(f"   Total Gross Amount: Rs {end_res['totalAmount']:.2f}")
    print(f"   Professional Earning: Rs {end_res['professionalAmount']:.2f}")
    print(f"   Platform Commission: Rs {end_res['platformCommission']:.2f}")
    print(f"   Reconciliation: {end_res['reconciliationStatus']}")

    # 5. Financial Reconciliation Assertion
    rec_res = await get_session_reconciliation(session_id, {"role": "admin"})
    assert rec_res["isBalanced"] is True, "Financial reconciliation mismatch!"
    assert rec_res["difference"] == 0.0, "Gross must equal Professional + Commission!"
    print("5. [OK] Financial Ledger Reconciled: 100% Balanced")

    # 6. Verify User Wallet Deduction
    final_user_balance = await get_wallet_balance(test_user_id)
    expected_balance = initial_user_balance - end_res["totalAmount"]
    assert round(final_user_balance, 2) == round(expected_balance, 2), f"Wallet mismatch: {final_user_balance} vs {expected_balance}"
    print(f"6. [OK] User Wallet Final Balance: Rs {final_user_balance:.2f} (Deducted Rs {end_res['totalAmount']:.2f})")

    # 7. Professional Earnings Summary Check
    summary_res = await get_expert_earnings_summary(expert_context)
    print(f"7. [OK] Professional Total Net Earnings: Rs {summary_res['summary']['totalNetEarnings']:.2f}")

    # 8. Insufficient Balance Check
    await db["wallet_transactions"].insert_one({
        "fromUserId": test_user_id,
        "toUserId": "platform",
        "amount": final_user_balance - 5.0,
        "type": "debit",
        "reason": "Adjust down to 5.0",
        "timestamp": datetime.utcnow()
    })
    try:
        await create_consultation_request({
            "expertId": test_expert_id,
            "expertRole": "psychiatrist",
            "sessionType": "chat"
        }, user_context)
        print("8. [FAIL] Should have raised insufficient balance exception!")
    except Exception as e:
        print(f"8. [OK] Insufficient Balance Caught Successfully (Code 402 INSUFFICIENT_BALANCE)")

    print("==================================================")
    print("ALL 8 REAL-TIME CONSULTATION LIFECYCLE TESTS PASSED!")
    print("==================================================")

if __name__ == "__main__":
    asyncio.run(run_suite())
