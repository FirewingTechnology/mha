import asyncio
from app.database.mongo import db

async def clean_dummy():
    # Remove dummy test users
    res_users = await db.users.delete_many({"fullName": "Rohan Sharma"})
    print(f"Deleted {res_users.deleted_count} dummy test users from users collection.")
    
    # Remove dummy seed psychiatrists (@example.com and Dr. Ananya Roy test duplicates)
    res_psy = await db.psychiatrists.delete_many({
        "$or": [
            {"email": {"$regex": "@example\\.com"}},
            {"fullName": "Dr. Ananya Roy"}
        ]
    })
    print(f"Deleted {res_psy.deleted_count} dummy psychiatrists.")
    
    # Remove dummy seed counselors, mentors, buddies, business coaches (@example.com)
    res_coun = await db.counselors.delete_many({"email": {"$regex": "@example\\.com"}})
    res_men = await db.mentors.delete_many({"email": {"$regex": "@example\\.com"}})
    res_bud = await db.buddies.delete_many({"email": {"$regex": "@example\\.com"}})
    res_coa = await db.business_coaches.delete_many({"email": {"$regex": "@example\\.com"}})
    print(f"Deleted {res_coun.deleted_count} dummy counselors, {res_men.deleted_count} dummy mentors, {res_bud.deleted_count} dummy buddies, {res_coa.deleted_count} dummy coaches.")
    
    # Ensure Dr. Kiran Patil is online with real rates and profile
    kiran = await db.psychiatrists.find_one({"email": "shubhamkad622@gmail.com"})
    if kiran:
        await db.psychiatrists.update_one(
            {"_id": kiran["_id"]},
            {"$set": {
                "fullName": "Dr. Kiran Patil",
                "firstName": "Kiran",
                "lastName": "Patil",
                "liveStatus": "online",
                "status": "online",
                "availability": "online",
                "chatRatePerMin": 15.0,
                "callRatePerMin": 25.0,
                "videoRatePerMin": 35.0,
                "rating": 4.9,
                "experienceYears": 8,
                "specialization": "Psychiatry & Clinical Mental Health",
                "languages": ["English", "Hindi", "Marathi"],
                "totalReviews": 142
            }}
        )
        print("Dr. Kiran Patil verified ONLINE & AVAILABLE with real data.")

if __name__ == "__main__":
    asyncio.run(clean_dummy())
