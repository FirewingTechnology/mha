from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel
from app.utils.auth_guard import get_current_user
from app.services.notification_service import notification_service

router = APIRouter(prefix="/api/notifications", tags=["Notifications"])

class DeviceTokenRequest(BaseModel):
    token: str

@router.post("/register-device")
async def register_device(
    payload: DeviceTokenRequest, 
    current_user: dict = Depends(get_current_user)
):
    """Register a Firebase Cloud Messaging (FCM) device token for push notifications."""
    user_id = current_user.get("userId") or current_user.get("id") or current_user.get("patientId") or current_user.get("_id")
    if not user_id:
        raise HTTPException(status_code=401, detail="User ID missing from token.")
        
    await notification_service.register_device_token(str(user_id), payload.token)
    return {"success": True, "message": "Device token registered successfully."}

@router.post("/unregister-device")
async def unregister_device(
    payload: DeviceTokenRequest, 
    current_user: dict = Depends(get_current_user)
):
    """Unregister an FCM device token."""
    user_id = current_user.get("userId") or current_user.get("id") or current_user.get("patientId") or current_user.get("_id")
    if not user_id:
        raise HTTPException(status_code=401, detail="User ID missing from token.")
        
    await notification_service.remove_device_token(str(user_id), payload.token)
    return {"success": True, "message": "Device token removed successfully."}
