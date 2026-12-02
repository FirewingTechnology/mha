import asyncio
import aiohttp
import time
import uuid

# Configuration
BASE_URL = "http://127.0.0.1:8000"
test_levels = [10, 25, 50]

async def simulate_call(session, call_id):
    start_time = time.time()
    try:
        # Simulate getting Zego token / initializing call
        async with session.get(f"{BASE_URL}/health/detailed", timeout=5) as resp:
            status = resp.status
            await resp.read()
            elapsed = (time.time() - start_time) * 1000
            if status == 200:
                return (True, elapsed, "")
            else:
                return (False, elapsed, f"HTTP {status}")
    except Exception as e:
        elapsed = (time.time() - start_time) * 1000
        return (False, elapsed, str(e))

async def run_load_test(num_calls: int):
    print(f"\n--- Starting Load Test: {num_calls} Concurrent Calls ---")
    async with aiohttp.ClientSession() as session:
        tasks = []
        for i in range(num_calls):
            tasks.append(simulate_call(session, f"test_call_{uuid.uuid4().hex}"))
        
        start_time = time.time()
        results = await asyncio.gather(*tasks)
        total_time = time.time() - start_time
        
    success_count = sum(1 for r in results if r[0])
    fail_count = sum(1 for r in results if not r[0])
    avg_latency = sum(r[1] for r in results) / len(results) if results else 0
    
    print(f"Results for {num_calls} calls:")
    print(f"  Success: {success_count}/{num_calls}")
    print(f"  Failures: {fail_count}/{num_calls}")
    print(f"  Avg Latency: {avg_latency:.2f} ms")
    print(f"  Total Time: {total_time:.2f} s")
    if fail_count > 0:
        errors = [r[2] for r in results if not r[0]]
        print(f"  Sample Errors: {errors[:3]}")
        
    return success_count == num_calls

async def main():
    print("MHA Video Call Load Testing script started.")
    all_passed = True
    for level in test_levels:
        success = await run_load_test(level)
        if not success:
            all_passed = False
        await asyncio.sleep(2) # Cooldown between tests
        
    print("\nLoad Testing Completed.")
    print(f"Status: {'PASSED' if all_passed else 'DEGRADED/FAILED'}")

if __name__ == "__main__":
    asyncio.run(main())
