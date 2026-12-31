import re
from fastapi import APIRouter, Depends, HTTPException
from typing import Dict, Any, List
from app.database.mongo import db, patient_collection, appointment_collection, payment_collection, psychiatrist_collection
from app.utils.dependencies import get_current_user

router = APIRouter(prefix="/api/admin/search", tags=["Enterprise Global Search"])

def get_admin(current_user: dict = Depends(get_current_user)):
    if current_user.get("role") not in ["admin", "super_admin", "operations_admin"]:
        raise HTTPException(status_code=403, detail="Admin access required")
    return current_user

@router.get("")
async def global_search(q: str, admin: dict = Depends(get_admin)):
    if not q or len(q) < 2:
        return {"success": True, "data": []}
    
    try:
        results = []
        regex_query = {"$regex": re.escape(q), "$options": "i"}

        # Search Patients
        patients = await patient_collection.find({
            "$or": [{"firstName": regex_query}, {"lastName": regex_query}, {"email": regex_query}, {"mobileNumber": regex_query}]
        }, {"_id": 0, "userId": 1, "firstName": 1, "lastName": 1, "email": 1}).limit(5).to_list(5)
        for p in patients:
            results.append({"type": "PATIENT", "id": p.get("userId"), "label": f"{p.get('firstName')} {p.get('lastName')} - {p.get('email')}"})

        # Search Professionals
        docs = await psychiatrist_collection.find({
            "$or": [{"firstName": regex_query}, {"lastName": regex_query}, {"email": regex_query}]
        }, {"_id": 0, "doctorId": 1, "firstName": 1, "lastName": 1}).limit(5).to_list(5)
        for d in docs:
            results.append({"type": "PROFESSIONAL", "id": d.get("doctorId"), "label": f"Dr. {d.get('firstName')} {d.get('lastName')}"})

        # Search Appointments (by ID)
        appts = await appointment_collection.find({"appointmentId": regex_query}, {"_id": 0, "appointmentId": 1, "patientName": 1}).limit(5).to_list(5)
        for a in appts:
            results.append({"type": "APPOINTMENT", "id": a.get("appointmentId"), "label": f"Appt #{a.get('appointmentId')} - {a.get('patientName')}"})

        # Search Payments (by ID)
        payments = await payment_collection.find({"payment_id": regex_query}, {"_id": 0, "payment_id": 1, "amount_inr": 1}).limit(5).to_list(5)
        for p in payments:
            results.append({"type": "PAYMENT", "id": p.get("payment_id"), "label": f"Pay #{p.get('payment_id')} - ₹{p.get('amount_inr')}"})

        return {"success": True, "data": results}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
