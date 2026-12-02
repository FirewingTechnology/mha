import asyncio
import uuid
import httpx
from fastapi.testclient import TestClient

from app.main import app
from app.database.mongo import db

client = TestClient(app)

def test_marketplace_e2e():
    print("=== STARTING MARKETPLACE E2E TEST ===")
    
    # 1. Setup Test Data
    user_id = str(uuid.uuid4())
    expert_id = str(uuid.uuid4())
    
def setup_db(user_id, expert_id):
    from pymongo import MongoClient
    import os
    from dotenv import load_dotenv
    load_dotenv()
    uri = os.environ.get("MONGODB_URI", "mongodb://localhost:27017")
    sync_client = MongoClient(uri)
    sync_db = sync_client["mental_health"] 
    
    sync_db["users"].insert_one({
        "userId": user_id, 
        "email": "testuser@example.com", 
        "name": "Test User",
        "role": "user"
    })
    
    sync_db["counselors"].insert_one({
        "_id": expert_id, 
        "email": "expert@example.com", 
        "name": "Test Expert",
        "role": "counselor",
        "liveStatus": "online",
        "queueCount": 0
    })
    
    sync_db["wallet_transactions"].insert_one({
        "userId": user_id,
        "amount": 500,
        "reason": "Test Initial Balance",
        "type": "credit"
    })

def test_marketplace_e2e():
    print("=== STARTING MARKETPLACE E2E TEST ===")
    
    # 1. Setup Test Data
    user_id = str(uuid.uuid4())
    expert_id = str(uuid.uuid4())
    
    setup_db(user_id, expert_id)
    
    # Authenticate (Mock JWT or override dependency)
    # Actually, we can just use the login endpoint to get a real token if we create a real user with password
    # For now, let's just override `get_current_user` in the app.
    
    from app.utils.dependencies import get_current_user
    
    def override_get_current_user_user():
        return {"userId": user_id, "role": "user", "_id": user_id}
        
    def override_get_current_user_expert():
        return {"userId": expert_id, "role": "counselor", "roleUserId": expert_id, "_id": expert_id}
        
    app.dependency_overrides[get_current_user] = override_get_current_user_user
    
    print("1. User Login [Mocked via Override]")
    
    # 2. Discover Expert
    # (Just an assumption that they find `expert_id`)
    print("2. Discover Expert: ", expert_id)
    
    # 3. Reserve Wallet / Start Session
    payload = {
        "userId": user_id,
        "expertId": expert_id,
        "expertRole": "counselor",
        "sessionType": "voice",
        "ratePerMinute": 10
    }
    res = client.post("/live_sessions/start", json=payload)
    print("3. Start Session Response:", res.status_code, res.json())
    assert res.status_code == 200, res.text
    session_id = res.json()["sessionId"]
    
    # 4. Join Queue (Optional / Informational)
    queue_payload = {"userId": user_id, "expertId": expert_id}
    q_res = client.post("/queue/join", json=queue_payload)
    print("4. Join Queue Response:", q_res.status_code, q_res.json())
    
    # 5. Expert Accept
    # Switch token to expert
    app.dependency_overrides[get_current_user] = override_get_current_user_expert
    
    # If the flow uses call_meet_routes, they might call /calls/initiate
    # But let's assume they just "accept" the queue
    l_res = client.post("/queue/leave", json=queue_payload)
    print("5. Expert Accepts (Leaves Queue):", l_res.status_code, l_res.json())
    
    # 6. Voice Call (Simulated by Ping)
    # Switch back to user
    app.dependency_overrides[get_current_user] = override_get_current_user_user
    
    print("6. Voice Call (Pinging 3 times to simulate 1.5 mins)")
    for i in range(3):
        ping_res = client.post("/live_sessions/ping", json={"sessionId": session_id})
        print(f"   Ping {i+1}:", ping_res.status_code, ping_res.json())
        
    # 7. End Session
    end_payload = {"sessionId": session_id, "expertRole": "counselor"}
    end_res = client.post("/live_sessions/end", json=end_payload)
    print("7 & 8. End Session & Settlement Response:", end_res.status_code, end_res.json())
    
    # 9. History (Admin Active -> should not be there)
    # 10. AI Summary (Trigger and Fetch)
    trigger_res = client.post(f"/ai_consultation/summary/trigger/{session_id}/{expert_id}")
    print("10a. AI Summary Trigger:", trigger_res.status_code, trigger_res.json())
    
    sum_res = client.get(f"/ai_consultation/summary/{session_id}")
    print("10b. AI Summary Fetch:", sum_res.status_code, sum_res.json())
    
    print("=== MARKETPLACE E2E TEST COMPLETED ===")

if __name__ == "__main__":
    test_marketplace_e2e()
