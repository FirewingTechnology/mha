import asyncio
import pymongo
from app.database.mongo import db

async def create_unique_appointment_indexes():
    print("Creating unique indexes for appointment data integrity...")

    # Unique index for Psychiatrist (doctor) appointments
    try:
        await db["appointments"].create_index(
            [("doctorId", pymongo.ASCENDING), ("date", pymongo.ASCENDING), ("startTime", pymongo.ASCENDING)],
            unique=True,
            partialFilterExpression={"doctorId": {"$exists": True}, "status": "BOOKED"},
            name="unique_psychiatrist_slot"
        )
        print("Success: Unique index 'unique_psychiatrist_slot' created.")
    except Exception as e:
        print(f"Error creating 'unique_psychiatrist_slot': {e}")

    # Unique index for Counselor appointments
    try:
        await db["appointments"].create_index(
            [("counselorId", pymongo.ASCENDING), ("date", pymongo.ASCENDING), ("startTime", pymongo.ASCENDING)],
            unique=True,
            partialFilterExpression={"counselorId": {"$exists": True}, "status": "BOOKED"},
            name="unique_counselor_slot"
        )
        print("Success: Unique index 'unique_counselor_slot' created.")
    except Exception as e:
        print(f"Error creating 'unique_counselor_slot': {e}")

    # ── Index for billing loop: monitor_calls queries {status: "accepted"} every 10 s
    try:
        await db["calls"].create_index(
            [("status", pymongo.ASCENDING), ("updatedAt", pymongo.ASCENDING)],
            name="calls_status_updatedAt"
        )
        print("Success: Index 'calls_status_updatedAt' created.")
    except Exception as e:
        print(f"Error creating 'calls_status_updatedAt': {e}")

if __name__ == "__main__":
    asyncio.run(create_unique_appointment_indexes())
