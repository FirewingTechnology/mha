import asyncio
import os
import sys
import random
from datetime import datetime

# Add parent directory to path
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from motor.motor_asyncio import AsyncIOMotorClient
from app.utils.constants import hash_password

MONGODB_URI = os.getenv("MONGODB_URI")
if not MONGODB_URI:
    raise ValueError("MONGODB_URI environment variable is strictly required")
DB_NAME = "mental_health"

experts_data = {
    "psychiatrists": [
        {
            "fullName": "Dr. Kiran Patil",
            "firstName": "Kiran",
            "lastName": "Patil",
            "email": "shubhamkad622@gmail.com",
            "username": "shubhamkad622@gmail.com",
            "role": "psychiatrist",
            "liveStatus": "online",
            "status": "online",
            "availability": "online",
            "isOnline": True,
            "rating": 4.9,
            "chatRatePerMin": 15.0,
            "callRatePerMin": 25.0,
            "videoRatePerMin": 35.0,
            "chargePerMinute": 15.0,
            "profilePhoto": "https://images.unsplash.com/photo-1622253692010-333f2da6031d?q=80&w=400&auto=format&fit=crop",
            "totalReviews": 342,
            "specialization": "Clinical Psychiatry",
            "experienceYears": 8,
            "language": ["English", "Hindi", "Marathi"],
            "shortBio": "Compassionate psychiatrist specializing in anxiety, stress and depression management.",
            "isApproved": True,
            "isActive": True,
            "isDeleted": False
        },
        {
            "fullName": "Dr. Sarah Jenkins",
            "email": "sarah.jenkins@example.com",
            "liveStatus": "online",
            "rating": 4.9,
            "chatRatePerMin": 15.0,
            "callRatePerMin": 25.0,
            "videoRatePerMin": 40.0,
            "profilePhoto": "https://randomuser.me/api/portraits/women/44.jpg",
            "totalReviews": 342,
            "specialization": "Clinical Psychiatry",
            "experienceYears": 12,
            "shortBio": "Compassionate psychiatrist specializing in anxiety and depression management."
        },
        {
            "fullName": "Dr. Mark Ronson",
            "email": "mark.ronson@example.com",
            "liveStatus": "busy",
            "rating": 4.7,
            "chatRatePerMin": 12.0,
            "callRatePerMin": 20.0,
            "videoRatePerMin": 35.0,
            "profilePhoto": "https://randomuser.me/api/portraits/men/32.jpg",
            "totalReviews": 185,
            "specialization": "Cognitive Behavioral Therapy",
            "experienceYears": 8,
            "shortBio": "Helping you rewire your thoughts and habits for a healthier mind."
        },
        {
            "fullName": "Dr. Elena Gilbert",
            "email": "elena.gilbert@example.com",
            "liveStatus": "online",
            "rating": 5.0,
            "chatRatePerMin": 20.0,
            "callRatePerMin": 30.0,
            "videoRatePerMin": 50.0,
            "profilePhoto": "https://randomuser.me/api/portraits/women/68.jpg",
            "totalReviews": 512,
            "specialization": "Trauma & PTSD",
            "experienceYears": 15,
            "shortBio": "Specialist in trauma recovery with a holistic approach."
        }
    ],
    "counselors": [
        {
            "fullName": "Emily Clark",
            "email": "emily.clark@example.com",
            "liveStatus": "online",
            "rating": 4.8,
            "chatRatePerMin": 8.0,
            "callRatePerMin": 15.0,
            "videoRatePerMin": 25.0,
            "profilePhoto": "https://randomuser.me/api/portraits/women/12.jpg",
            "totalReviews": 210,
            "specialization": "Relationship Counseling",
            "experienceYears": 5,
            "shortBio": "Guiding couples and individuals towards healthier relationships."
        },
        {
            "fullName": "James Wilson",
            "email": "james.wilson@example.com",
            "liveStatus": "offline",
            "rating": 4.6,
            "chatRatePerMin": 7.5,
            "callRatePerMin": 14.0,
            "videoRatePerMin": 22.0,
            "profilePhoto": "https://randomuser.me/api/portraits/men/45.jpg",
            "totalReviews": 134,
            "specialization": "Career Counseling",
            "experienceYears": 6,
            "shortBio": "Helping you find your true passion and navigate career transitions."
        }
    ],
    "mentors": [
        {
            "fullName": "Alicia Keys",
            "email": "alicia.keys@example.com",
            "liveStatus": "online",
            "rating": 4.9,
            "chatRatePerMin": 10.0,
            "callRatePerMin": 18.0,
            "videoRatePerMin": 30.0,
            "profilePhoto": "https://randomuser.me/api/portraits/women/24.jpg",
            "totalReviews": 420,
            "specialization": "Life Coaching",
            "experienceYears": 10,
            "shortBio": "Empowering you to reach your full potential and achieve life balance."
        },
        {
            "fullName": "David Beckham",
            "email": "david.beckham@example.com",
            "liveStatus": "online",
            "rating": 4.5,
            "chatRatePerMin": 9.0,
            "callRatePerMin": 16.0,
            "videoRatePerMin": 28.0,
            "profilePhoto": "https://randomuser.me/api/portraits/men/61.jpg",
            "totalReviews": 89,
            "specialization": "Fitness & Wellness",
            "experienceYears": 4,
            "shortBio": "Connecting physical wellness with mental health for a stronger you."
        }
    ],
    "business_coaches": [
        {
            "fullName": "Robert Kiyosaki",
            "email": "robert.k@example.com",
            "liveStatus": "busy",
            "rating": 4.7,
            "chatRatePerMin": 25.0,
            "callRatePerMin": 40.0,
            "videoRatePerMin": 60.0,
            "profilePhoto": "https://randomuser.me/api/portraits/men/82.jpg",
            "totalReviews": 315,
            "specialization": "Startup Growth",
            "experienceYears": 20,
            "shortBio": "Scaling businesses and overcoming entrepreneurial burnout."
        }
    ],
    "buddies": [
        {
            "fullName": "Samwise Gamgee",
            "email": "sam.g@example.com",
            "liveStatus": "online",
            "rating": 4.9,
            "chatRatePerMin": 5.0,
            "callRatePerMin": 10.0,
            "videoRatePerMin": 15.0,
            "profilePhoto": "https://randomuser.me/api/portraits/men/15.jpg",
            "totalReviews": 1024,
            "specialization": "Peer Support",
            "experienceYears": 3,
            "shortBio": "A friendly ear to listen when you just need someone to talk to."
        },
        {
            "fullName": "Luna Lovegood",
            "email": "luna.l@example.com",
            "liveStatus": "online",
            "rating": 4.8,
            "chatRatePerMin": 5.5,
            "callRatePerMin": 11.0,
            "videoRatePerMin": 16.0,
            "profilePhoto": "https://randomuser.me/api/portraits/women/55.jpg",
            "totalReviews": 845,
            "specialization": "Active Listening",
            "experienceYears": 2,
            "shortBio": "Providing a safe, non-judgmental space for you to express yourself."
        }
    ]
}

async def seed_experts():
    client = AsyncIOMotorClient(MONGODB_URI)
    db = client[DB_NAME]
    
    print("Connecting to MongoDB...")
    await client.admin.command('ping')
    print("Connected successfully")

    for collection_name, experts in experts_data.items():
        collection = db[collection_name]
        
        # We can clear existing experts or just add new ones.
        # Let's drop the collection to remove old dummy data.
        await collection.delete_many({})
        print(f"Cleared existing data in {collection_name}")
        
        for expert in experts:
            # Set created at date and default credentials
            expert["createdAt"] = datetime.utcnow()
            expert["isVerified"] = True
            expert["password"] = hash_password("Amol@1234#")
            
            result = await collection.insert_one(expert)
            print(f"Added {expert['fullName']} to {collection_name}")
            
    print("All realistic experts seeded successfully!")
    client.close()

if __name__ == "__main__":
    asyncio.run(seed_experts())
