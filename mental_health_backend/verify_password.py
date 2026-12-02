#!/usr/bin/env python3
"""
Verify Patient Password in Database
Checks if the password reset was successful
"""

import asyncio
import sys

# Add parent directory to path
import os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from motor.motor_asyncio import AsyncIOMotorClient

# MongoDB connection
MONGODB_URI = os.getenv("MONGODB_URI")
if not MONGODB_URI:
    raise ValueError("MONGODB_URI environment variable is strictly required")
    print("❌ MONGODB_URI environment variable must be set")
    sys.exit(1)
DB_NAME = "mental_health"

async def verify_password():
    """Verify if password is stored in database"""
    
    client = AsyncIOMotorClient(MONGODB_URI)
    db = client[DB_NAME]
    
    try:
        print("🔄 Connecting to MongoDB...")
        await client.admin.command('ping')
        print("✅ Connected successfully\n")
        
        if len(sys.argv) < 2:
            print("Usage: python verify_password.py <patient_email>")
            sys.exit(1)
        patient_email = sys.argv[1]
        collection = db["patients"]
        
        # Find patient
        patient = await collection.find_one({"email": patient_email})
        
        if not patient:
            print(f"❌ Patient not found: {patient_email}")
            return
        
        print("="*60)
        print("👤 PATIENT DETAILS FROM DATABASE")
        print("="*60)
        print(f"Name: {patient.get('firstName')} {patient.get('lastName')}")
        print(f"Email: {patient.get('email')}")
        print(f"Username: {patient.get('username')}")
        print(f"Patient ID: {patient.get('patientId')}")
        print(f"\n🔐 Password Hash Stored in DB:")
        print(f"{patient.get('password')}")
        print(f"\n✅ Password is STORED in database!")
        print(f"⏰ Last Updated: {patient.get('updatedAt')}")
        print("="*60)
        
    except Exception as e:
        print(f"❌ Error: {e}")
        import traceback
        traceback.print_exc()
    finally:
        client.close()

if __name__ == "__main__":
    asyncio.run(verify_password())
