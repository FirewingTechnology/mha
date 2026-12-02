"""
Production-Ready Verification Suite:
1. Exact Scenario: User wallet = ₹30, Rate = ₹15/min, 2-min Auto Termination at ₹0.
2. Direction A: User initiates End Chat -> Both sync & settle.
3. Direction B: Professional initiates End Chat -> Both sync & settle.
4. Concurrency & Race Condition: 4 concurrent endpoints (User, Pro, Auto-Ticker, Admin) -> Exactly ONE atomic debit/credit.
"""

import asyncio
import uuid
from datetime import datetime, timedelta, timezone
from bson import ObjectId

# MongoDB & Backend services
from app.database.mongo import db
from app.services.live_session_routes import (
    finalize_consultation_session,
    ping_session
)
from app.services.wallet_service import (
    get_wallet_balance,
    update_wallet_balance
)

async def setup_test_user_and_expert(user_initial_bal: float, expert_initial_bal: float):
    user_id = f"test_user_{uuid.uuid4().hex[:8]}"
    expert_id = f"test_expert_{uuid.uuid4().hex[:8]}"

    # Reset test wallets
    await db["wallet"].delete_many({"userId": {"$in": [user_id, expert_id]}})
    await db["wallet_transactions"].delete_many({"$or": [{"fromUserId": user_id}, {"toUserId": user_id}, {"fromUserId": expert_id}, {"toUserId": expert_id}]})
    await db["expert_earnings"].delete_many({"expertId": expert_id})

    # Credit initial balances
    if user_initial_bal > 0:
        await update_wallet_balance(user_id, user_initial_bal, reason="Initial Test Balance", emit_socket_event=False)
    if expert_initial_bal > 0:
        await update_wallet_balance(expert_id, expert_initial_bal, reason="Initial Expert Balance", emit_socket_event=False)

    return user_id, expert_id

async def run_scenario_1_zero_balance_auto_termination():
    print("\n" + "="*70)
    print("SCENARIO 1: User Wallet = Rs 30.00, Rate = Rs 15/min -> 2-Min Auto Termination")
    print("="*70)

    user_id, expert_id = await setup_test_user_and_expert(30.0, 100.0)
    u_bal = await get_wallet_balance(user_id)
    e_bal = await get_wallet_balance(expert_id)
    print(f"[INIT] User Balance: Rs {u_bal:.2f}, Expert Balance: Rs {e_bal:.2f}")
    assert u_bal == 30.0
    assert e_bal == 100.0

    # Create active session started 115 seconds ago (2 minutes billable: 115s -> 2 mins)
    session_id = f"SES_AUTO_{uuid.uuid4().hex[:8]}"
    now = datetime.now(timezone.utc)
    start_time = now - timedelta(seconds=115)

    await db["live_sessions"].insert_one({
        "sessionId": session_id,
        "userId": user_id,
        "expertId": expert_id,
        "ratePerMinute": 15.0,
        "rateSnapshotPaise": 1500,
        "platformCommissionPercent": 15,
        "status": "ACTIVE",
        "sessionType": "chat",
        "connectedAt": start_time,
        "billingStartedAt": start_time,
        "createdAt": start_time,
    })

    # Trigger server ping ticker
    ping_result = await ping_session({"sessionId": session_id})
    print(f"[TICKER RESULT] Status: {ping_result.get('status')}, Warning: {ping_result.get('warningLevel')}")
    assert ping_result.get("status") == "terminated"
    assert ping_result.get("warningLevel") == "AUTO_TERMINATED"

    # Verify Database state
    sess_doc = await db["live_sessions"].find_one({"sessionId": session_id})
    assert sess_doc["status"] in ("COMPLETED", "TERMINATED")
    assert sess_doc["durationMinutes"] == 2
    assert sess_doc["totalAmount"] == 30.0
    assert sess_doc["professionalAmount"] == 25.50
    assert sess_doc["platformCommission"] == 4.50

    # Verify Wallets
    u_final = await get_wallet_balance(user_id)
    e_final = await get_wallet_balance(expert_id)
    print(f"[FINAL] User Wallet: Rs {u_final:.2f} (Expected: Rs 0.00)")
    print(f"[FINAL] Expert Wallet: Rs {e_final:.2f} (Expected: Rs 125.50)")
    assert u_final == 0.0, f"Expected 0.0, got {u_final}"
    assert e_final == 125.50, f"Expected 125.50, got {e_final}"

    # Verify Expert Earnings collection
    earning_doc = await db["expert_earnings"].find_one({"sessionId": session_id})
    assert earning_doc is not None
    assert earning_doc["professionalAmount"] == 25.50
    assert earning_doc["platformCommission"] == 4.50
    print("[PASS] Scenario 1 verified with 100% precision.")

async def run_scenario_2_user_and_pro_termination_directions():
    print("\n" + "="*70)
    print("SCENARIO 2: Both-Direction Termination (User End vs Professional End)")
    print("="*70)

    # 2A: User Ends Session
    user_id_a, expert_id_a = await setup_test_user_and_expert(100.0, 50.0)
    sid_a = f"SES_USER_END_{uuid.uuid4().hex[:8]}"
    start_a = datetime.now(timezone.utc) - timedelta(seconds=65) # 2 mins billable

    await db["live_sessions"].insert_one({
        "sessionId": sid_a,
        "userId": user_id_a,
        "expertId": expert_id_a,
        "ratePerMinute": 20.0,
        "rateSnapshotPaise": 2000,
        "platformCommissionPercent": 15,
        "status": "ACTIVE",
        "sessionType": "chat",
        "connectedAt": start_a,
        "createdAt": start_a,
    })

    receipt_a = await finalize_consultation_session(sid_a, reason="User clicked End Chat", actor_id=user_id_a, actor_role="user")
    print(f"[USER END] Billable Mins: {receipt_a['durationMinutes']}, Gross: Rs {receipt_a['totalAmount']}, Pro Net: Rs {receipt_a['professionalAmount']}")
    assert receipt_a["durationMinutes"] == 2
    assert receipt_a["totalAmount"] == 40.0
    assert receipt_a["professionalAmount"] == 34.00
    assert await get_wallet_balance(user_id_a) == 60.0
    assert await get_wallet_balance(expert_id_a) == 84.00

    # 2B: Professional Ends Session
    user_id_b, expert_id_b = await setup_test_user_and_expert(100.0, 50.0)
    sid_b = f"SES_PRO_END_{uuid.uuid4().hex[:8]}"
    start_b = datetime.now(timezone.utc) - timedelta(seconds=185) # 4 mins billable

    await db["live_sessions"].insert_one({
        "sessionId": sid_b,
        "userId": user_id_b,
        "expertId": expert_id_b,
        "ratePerMinute": 20.0,
        "rateSnapshotPaise": 2000,
        "platformCommissionPercent": 15,
        "status": "ACTIVE",
        "sessionType": "chat",
        "connectedAt": start_b,
        "createdAt": start_b,
    })

    receipt_b = await finalize_consultation_session(sid_b, reason="Professional clicked End Consultation", actor_id=expert_id_b, actor_role="counselor")
    print(f"[PRO END] Billable Mins: {receipt_b['durationMinutes']}, Gross: Rs {receipt_b['totalAmount']}, Pro Net: Rs {receipt_b['professionalAmount']}")
    assert receipt_b["durationMinutes"] == 4
    assert receipt_b["totalAmount"] == 80.0
    assert receipt_b["professionalAmount"] == 68.00
    assert await get_wallet_balance(user_id_b) == 20.0
    assert await get_wallet_balance(expert_id_b) == 118.00
    print("[PASS] Scenario 2 verified in both directions.")

async def run_scenario_3_concurrency_race_condition():
    print("\n" + "="*70)
    print("SCENARIO 3: Concurrency Race Condition (4 Simultaneous End Actions)")
    print("="*70)

    user_id, expert_id = await setup_test_user_and_expert(200.0, 0.0)
    sid = f"SES_RACE_{uuid.uuid4().hex[:8]}"
    start = datetime.now(timezone.utc) - timedelta(seconds=125) # 3 mins billable

    await db["live_sessions"].insert_one({
        "sessionId": sid,
        "userId": user_id,
        "expertId": expert_id,
        "ratePerMinute": 30.0,
        "rateSnapshotPaise": 3000,
        "platformCommissionPercent": 15,
        "status": "ACTIVE",
        "sessionType": "chat",
        "connectedAt": start,
        "createdAt": start,
    })

    # Launch 4 concurrent tasks targeting the EXACT same session
    results = await asyncio.gather(
        finalize_consultation_session(sid, reason="User End", actor_id=user_id, actor_role="user"),
        finalize_consultation_session(sid, reason="Pro End", actor_id=expert_id, actor_role="counselor"),
        finalize_consultation_session(sid, reason="INSUFFICIENT_BALANCE", actor_id="SYSTEM_TICKER", actor_role="system"),
        finalize_consultation_session(sid, reason="Admin Force End", actor_id="ADMIN", actor_role="admin"),
        return_exceptions=False
    )

    print(f"[CONCURRENCY] All 4 requests returned successfully without crashes.")
    for idx, r in enumerate(results):
        print(f"  Result {idx+1}: Status={r.get('status')}, Gross=Rs {r.get('totalAmount')}, Pro=Rs {r.get('professionalAmount')}")

    # Verify exactly ONE debit of Rs 90.00 occurred (3 mins * Rs 30 = Rs 90)
    u_bal = await get_wallet_balance(user_id)
    e_bal = await get_wallet_balance(expert_id)
    print(f"[RACE FINAL] User Wallet: Rs {u_bal:.2f} (Expected: Rs 110.00)")
    print(f"[RACE FINAL] Expert Wallet: Rs {e_bal:.2f} (Expected: Rs 76.50)")
    assert u_bal == 110.0, f"Expected 110.0, got {u_bal}"
    assert e_bal == 76.50, f"Expected 76.50, got {e_bal}"

    # Verify Transaction Ledger count
    user_txs = await db["wallet_transactions"].find({"fromUserId": user_id, "type": "CONSULTATION_DEBIT"}).to_list(length=100)
    pro_txs = await db["wallet_transactions"].find({"toUserId": expert_id, "type": "PROFESSIONAL_EARNING"}).to_list(length=100)
    expert_earnings_records = await db["expert_earnings"].find({"sessionId": sid}).to_list(length=100)

    print(f"[LEDGER AUDIT] User Debit Records: {len(user_txs)} (Expected: 1)")
    print(f"[LEDGER AUDIT] Pro Credit Records: {len(pro_txs)} (Expected: 1)")
    print(f"[LEDGER AUDIT] Expert Earnings Records: {len(expert_earnings_records)} (Expected: 1)")

    assert len(user_txs) == 1, f"Expected exactly 1 user debit, found {len(user_txs)}"
    assert len(pro_txs) == 1, f"Expected exactly 1 pro credit, found {len(pro_txs)}"
    assert len(expert_earnings_records) == 1, f"Expected exactly 1 earnings record, found {len(expert_earnings_records)}"

    print("[PASS] Scenario 3 verified: 100% Atomic, Idempotent, and Race-Safe!")

async def main():
    try:
        await run_scenario_1_zero_balance_auto_termination()
        await run_scenario_2_user_and_pro_termination_directions()
        await run_scenario_3_concurrency_race_condition()
        print("\n" + "="*70)
        print("ALL EDGE CASES & CONCURRENCY AUDITS PASSED!")
        print("="*70)
    finally:
        pass

if __name__ == "__main__":
    asyncio.run(main())
