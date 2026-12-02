import os
import firebase_admin
from firebase_admin import credentials, messaging
from app.database.mongo import db
import sentry_sdk
from app.utils.alert_manager import alert_manager

# Initialize Firebase Admin SDK
def init_firebase():
    # Only initialize if it hasn't been initialized yet
    if not firebase_admin._apps:
        cred_path = os.getenv("FIREBASE_CREDENTIALS", "serviceAccountKey.json")
        is_prod = os.getenv("ENVIRONMENT") == "production"
        try:
            if os.path.exists(cred_path):
                cred = credentials.Certificate(cred_path)
                firebase_admin.initialize_app(cred)
                print("✅ Firebase Admin SDK initialized successfully.")
            else:
                if is_prod:
                    raise RuntimeError(f"BLOCKER: Firebase credentials not found at {cred_path} in production.")
                print(f"⚠️ Firebase credentials not found at {cred_path}. Push notifications will be mocked.")
        except Exception as e:
            if is_prod and not isinstance(e, RuntimeError):
                raise RuntimeError(f"BLOCKER: Failed to initialize Firebase Admin SDK in production: {e}")
            if not is_prod:
                print(f"❌ Failed to initialize Firebase Admin SDK: {e}")

class NotificationService:
    @staticmethod
    async def get_user_device_tokens(user_id: str) -> list[str]:
        doc = await db["user_devices"].find_one({"userId": user_id})
        if doc and doc.get("tokens"):
            return doc.get("tokens")
        return []

    @staticmethod
    async def register_device_token(user_id: str, token: str):
        await db["user_devices"].update_one(
            {"userId": user_id},
            {"$addToSet": {"tokens": token}},
            upsert=True
        )

    @staticmethod
    async def remove_device_token(user_id: str, token: str):
        await db["user_devices"].update_one(
            {"userId": user_id},
            {"$pull": {"tokens": token}}
        )

    @staticmethod
    async def send_notification(
        user_id: str, 
        title: str, 
        body: str, 
        data: dict = None, 
        notification_type: str = "general"
    ):
        tokens = await NotificationService.get_user_device_tokens(user_id)
        if not tokens:
            return {"success": False, "reason": "No device tokens found."}

        if not firebase_admin._apps:
            if os.getenv("ENVIRONMENT") == "production":
                sentry_sdk.capture_message(f"BLOCKER: Attempted to send Firebase notification in production without initialized credentials. To: {user_id}", level="fatal")
                raise RuntimeError("BLOCKER: Attempted to send Firebase notification in production without initialized credentials.")
            
            mock_msg = f"[MOCK PUSH] To: {user_id} | Title: {title} | Body: {body}"
            print(mock_msg)
            sentry_sdk.capture_message(mock_msg, level="info")
            await alert_manager.send_webhook(f"🔔 `{mock_msg}`")
            return {"success": True, "mocked": True}

        if data is None:
            data = {}
        
        # FCM requires all payload data values to be strings
        stringified_data = {str(k): str(v) for k, v in data.items()}
        stringified_data["notification_type"] = notification_type

        message = messaging.MulticastMessage(
            notification=messaging.Notification(
                title=title,
                body=body,
            ),
            data=stringified_data,
            tokens=tokens,
        )

        try:
            response = messaging.send_multicast(message)
            
            # Remove stale tokens
            if response.failure_count > 0:
                sentry_sdk.capture_message(f"FCM Push failed for {response.failure_count} tokens (User: {user_id})", level="warning")
                
                stale_tokens = []
                for idx, resp in enumerate(response.responses):
                    if not resp.success:
                        # If the token is invalid or unregistered
                        if resp.exception and resp.exception.code in ['messaging/invalid-registration-token', 'messaging/registration-token-not-registered']:
                            stale_tokens.append(tokens[idx])
                
                if stale_tokens:
                    await db["user_devices"].update_one(
                        {"userId": user_id},
                        {"$pullAll": {"tokens": stale_tokens}}
                    )

            return {
                "success": response.success_count > 0,
                "success_count": response.success_count,
                "failure_count": response.failure_count
            }
        except Exception as e:
            print(f"Error sending FCM notification: {e}")
            return {"success": False, "error": str(e)}

notification_service = NotificationService()
