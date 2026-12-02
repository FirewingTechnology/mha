import asyncio
import httpx

import pytest

@pytest.mark.asyncio
async def test_appointment_booking():
    url = "http://127.0.0.1:8000/api/appointments"
    # Construct identical payloads for concurrent test
    payload = {
        "patientId": "user123",
        "doctorId": "doctor456",
        "date": "2026-06-05",
        "startTime": "10:00 AM",
        "endTime": "11:00 AM",
        "status": "scheduled"
    }

    async with httpx.AsyncClient() as client:
        print("Sending 10 concurrent requests to book the exact same slot...")
        tasks = [client.post(url, json=payload) for _ in range(10)]
        results = await asyncio.gather(*tasks, return_exceptions=True)

        success_count = 0
        conflict_count = 0
        for r in results:
            if isinstance(r, httpx.Response):
                if r.status_code == 201:
                    success_count += 1
                elif r.status_code == 409:
                    conflict_count += 1

        print(f"Results: {success_count} Successes, {conflict_count} Conflicts")
        if success_count == 1 and conflict_count == 9:
            print("✅ Concurrency test PASSED! Distributed lock works perfectly.")
        else:
            print("❌ Concurrency test FAILED!")

if __name__ == "__main__":
    asyncio.run(test_appointment_booking())
