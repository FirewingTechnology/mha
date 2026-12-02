#from pymongo import MongoClient
from motor.motor_asyncio import AsyncIOMotorClient
import os
from dotenv import load_dotenv

load_dotenv()

# ✅ MongoDB Atlas as the ONLY persistent application database
MONGODB_URI = os.getenv("MONGODB_URI") or os.getenv("MONGO_URI")
if not MONGODB_URI:
    raise ValueError("MONGODB_URI environment variable is strictly required")

# Connect to the database
client = AsyncIOMotorClient(MONGODB_URI)
db = client["mental_health"]

# Existing collections
counselor_collection = db["counselors"]
psychiatrist_collection = db["psychiatrists"]  # Psychiatrists (can prescribe)
mentor_collection = db["mentors"]  # NEW: Mentors (can heal/support)
business_coach_collection = db["business_coaches"]  # NEW: Business coaches
buddy_collection = db["buddies"]  # NEW: Buddies (support only)
appointment_collection = db["appointments"]
department_collection = db["departments"]
admin_collection = db["admin"]
assessment_collection = db["user_assessments"]
assessment_questions_collection = db["assessments"]
payment_collection = db["payments"]
patient_collection =db["patients"]
refresh_token_collection = db["refresh_tokens"]
counter_collection = db["counters"]
chat_collection = db["chats"]
rooms_collection = db["rooms"]
user_assessments_collection = db["user_assessments"]
prescription_collection = db["prescriptions"]
psychiatrist_availability_collection = db["psychiatrist_availability"]
counselor_availability_collection = db["counselor_availability"]
medicine_collection = db["medicines"]
user_collection = db["users"]
calls_collection = db["calls"]
appointment_request_collection = db["appointment_requests"]
wallet_collection = db["wallet"]
review_collection = db["review"]
psychiatrist_call_rates = db["psychiatrist_call_rates"]
counselor_call_rates = db["counselor_call_rates"]
mentor_call_rates = db["mentor_call_rates"]  # NEW
business_coach_call_rates = db["business_coach_call_rates"]  # NEW
buddy_call_rates = db["buddy_call_rates"]  # NEW
self_talk_collection = db["self_talk"]  # ✅ NEW: Self-talk conversations
professional_privacy_settings = db["professional_privacy_settings"]  # NEW: Hide contact details from users
todo_collection = db["todos"]  # ✅ NEW: TODO management system
otp_collection = db["otps"]  # ✅ NEW: OTP storage for login verification
sessions_collection = db["sessions"]  # ✅ NEW: Multi-device session tracking
password_resets_collection = db["password_resets"]  # ✅ NEW: Single-use password resets
audit_logs_collection = db["audit_logs"]  # ✅ NEW: Authentication audit logs

# Phase 3 Collections
finance_audit_logs = db["finance_audit_logs"]
daily_metrics = db["daily_metrics"]
weekly_metrics = db["weekly_metrics"]
monthly_metrics = db["monthly_metrics"]
system_alerts = db["system_alerts"]

# Phase 4 Collections
support_tickets = db["support_tickets"]
ticket_replies = db["ticket_replies"]
cms_blogs = db["cms_blogs"]
cms_resources = db["cms_resources"]
cms_faqs = db["cms_faqs"]
broadcast_campaigns = db["broadcast_campaigns"]
admin_roles = db["admin_roles"]

# Phase 5 Collections
audit_events = db["audit_events"]
security_events = db["security_events"]
compliance_events = db["compliance_events"]
fraud_alerts = db["fraud_alerts"]
fraud_rules = db["fraud_rules"]

# NIVARA V2 — Live Marketplace Collections
live_sessions_collection = db["live_sessions"]
queues_collection = db["queues"]

# Phase 5 Expert Economy Collections
settlements_collection = db["settlements"]
commission_rules_collection = db["commission_rules"]
wallet_holds_collection = db["wallet_holds"]
refund_requests_collection = db["refund_requests"]
expert_followers_collection = db["expert_followers"]
expert_statistics_collection = db["expert_statistics"]
pricing_rules_collection = db["pricing_rules"]

# Phase 6 AI Growth & Creator Economy Collections
courses_collection = db["courses"]
communities_collection = db["communities"]
posts_collection = db["posts"]
subscriptions_collection = db["subscriptions"]
events_collection = db["events"]
expert_badges_collection = db["expert_badges"]
risk_scores_collection = db["risk_scores"]
recommendations_collection = db["recommendations"]
session_summaries_collection = db["session_summaries"]
enterprise_sponsors_collection = db["enterprise_sponsors"]

# Phase 7 Global Enterprise SaaS Collections
organizations_collection = db["organizations"]
roles_collection = db["roles"]
api_keys_collection = db["api_keys"]
webhooks_collection = db["webhooks"]
workflows_collection = db["workflows"]
data_snapshots_collection = db["data_snapshots"]
exchange_rates_collection = db["exchange_rates"]

# NIVARA V8 — Emotion Intelligence OS Collections
emotional_memory_collection = db["emotional_memory"]
risk_logs_collection = db["risk_logs"]
ai_journals_collection = db["ai_journals"]
recovery_timelines_collection = db["recovery_timelines"]
healing_activities_collection = db["healing_activities"]
anonymous_community_posts_collection = db["anonymous_community_posts"]

# NIVARA V9 — Emotion Intelligence OS 2.0 Collections
life_memory_collection = db["life_memory"]
digital_twin_collection = db["digital_twin"]
daily_coach_plans_collection = db["daily_coach_plans"]
family_members_collection = db["family_members"]
therapist_briefs_collection = db["therapist_briefs"]

# Insert sample appointment
# appointment_collection.insert_one({
#     "patientName": "John Doe",
#     "doctorName": "Dr. Asha Sharma",  # or use "counsellorName"
#     "timeSlot": "10:00 AM - 10:30 AM",
#     "date": "2025-08-01",
#     "status": "Pending"
# })


