import asyncio
import json
from app.database.redis_client import redis_manager

QUEUE_NAME = "notification_queue"

async def enqueue_notification(event_type: str, payload: dict):
    """
    Push a notification event to the Redis queue.
    event_type: e.g., 'APPOINTMENT_CREATED', 'PAYMENT_SUCCESS'
    """
    if not await redis_manager.is_healthy():
        print(f"Redis unavailable, skipping async queue for: {event_type}")
        return

    client = await redis_manager.get_client()
    if client:
        try:
            message = {
                "event": event_type,
                "payload": payload
            }
            await client.lpush(QUEUE_NAME, json.dumps(message))
            print(f"Enqueued notification: {event_type}")
        except Exception as e:
            print(f"Failed to enqueue notification: {e}")
    else:
        print("Redis unavailable, falling back to sync notification (no-op for now)")
        
async def process_notifications():
    """
    Background worker loop to process notifications.
    """
    print("Starting Notification Worker...")
    warned = False
    while True:
        try:
            # Check if redis is healthy before attempting operations
            if not await redis_manager.is_healthy():
                if not warned:
                    print("⚠️ Redis is not running or unreachable at localhost:6379. Notification worker paused. (Retrying every 30s)")
                    warned = True
                await asyncio.sleep(30)
                continue

            warned = False
            client = await redis_manager.get_client()
            if not client:
                await asyncio.sleep(30)
                continue

            # Block with a timeout (10s) so periodic health/cancellation checks work
            result = await client.brpop(QUEUE_NAME, timeout=10)
            if result:
                queue, data = result
                message = json.loads(data)
                
                # Process based on event type
                event = message.get("event")
                payload = message.get("payload")
                
                if event == "APPOINTMENT_CREATED":
                    print(f"Sending email for new appointment: {payload}")
                elif event == "APPOINTMENT_CANCELLED":
                    print(f"Sending cancellation notice: {payload}")
                elif event == "PAYMENT_SUCCESS":
                    print(f"Sending payment receipt: {payload}")
                elif event == "VERIFICATION_APPROVED":
                    print(f"Sending professional verification approval: {payload}")
                else:
                    print(f"Unknown event type: {event}")
                    
        except asyncio.CancelledError:
            break
        except Exception as e:
            if not warned:
                print(f"Notification worker connection issue: {str(e)}. (Retrying in 30s)")
                warned = True
            await asyncio.sleep(30)  # Wait before retrying

if __name__ == "__main__":
    asyncio.run(process_notifications())

