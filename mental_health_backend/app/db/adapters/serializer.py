"""
app/db/adapters/serializer.py — Anti-Corruption Adapter (ACL) Serializers
========================================================================
Maps PostgreSQL relational models into the exact canonical legacy JSON schemas
expected by all 5 NIVARA frontend clients (Flutter, React Admin, Founder App, Web).
Guarantees zero client-side breakage and zero schema mismatch.
"""

from typing import Optional, Dict, Any
from datetime import date, datetime
from app.db.postgres.models.users import User
from app.db.postgres.models.user_profiles import UserProfile
from app.db.postgres.models.professionals import Professional
from app.db.postgres.models.professional_rates import ProfessionalRate

def serialize_user_for_client(
    user: User,
    profile: Optional[UserProfile] = None,
    role: str = "user"
) -> Dict[str, Any]:
    """
    Serializes a PostgreSQL User record into the exact legacy JSON format
    consumed by Flutter (Universal Login, Patient Profile) and React Admin.
    """
    user_id_str = str(user.id)
    legacy_id = user.legacy_mongo_id or user_id_str
    custom_id = user.custom_id or user_id_str

    dob_formatted: Optional[str] = None
    if profile and profile.date_of_birth:
        if isinstance(profile.date_of_birth, (date, datetime)):
            dob_formatted = profile.date_of_birth.strftime("%d/%m/%Y")
        else:
            dob_formatted = str(profile.date_of_birth)

    return {
        "_id": legacy_id,
        "id": user_id_str,
        "userId": custom_id,
        "patientId": custom_id if role in ("user", "patient") else None,
        "doctorId": custom_id if role in ("psychiatrist", "doctor") else None,
        "counselorId": custom_id if role == "counselor" else None,
        "email": user.email or "",
        "phoneNumber": user.phone_number or "",
        "username": user.username or "",
        "role": role,
        "firstName": profile.first_name if profile else "",
        "lastName": profile.last_name if profile else "",
        "gender": profile.gender if profile else "",
        "dateOfBirth": dob_formatted,
        "avatarUrl": profile.avatar_url if profile else "",
        "profilePhoto": profile.avatar_url if profile else "",
        "city": profile.city if profile else "",
        "state": profile.state if profile else "",
        "country": profile.country if profile else "India",
        "hasUsedFreeTrial": profile.has_used_free_trial if profile else False,
        "isActive": user.is_active,
        "isVerified": user.is_verified,
        "createdAt": user.created_at.isoformat() if user.created_at else "",
        "updatedAt": user.updated_at.isoformat() if user.updated_at else "",
    }


def serialize_professional_for_client(
    prof: Professional,
    user: Optional[User] = None,
    profile: Optional[UserProfile] = None,
    rates: Optional[ProfessionalRate] = None
) -> Dict[str, Any]:
    """
    Serializes a Professional record into the discovery and profile format
    consumed by Flutter (`discover_screen.dart`, `therapist_card.dart`),
    React Admin (`ProfessionalsManagement.jsx`), and Next.js Web (`/experts`).
    Translates integer paise to decimal rupees for UI display.
    """
    prof_id_str = str(prof.id)
    user_obj = user or prof.user
    prof_rates = rates or prof.rates

    user_custom_id = user_obj.custom_id if user_obj else prof_id_str
    legacy_id = (user_obj.legacy_mongo_id if user_obj else None) or prof_id_str

    user_profile = profile or (user_obj.profile if user_obj else None)
    first_name = user_profile.first_name if user_profile else ""
    last_name = user_profile.last_name if user_profile else ""
    full_name = f"{first_name} {last_name}".strip() or "Healthcare Professional"
    avatar_url = user_profile.avatar_url if user_profile else ""

    chat_rate = prof_rates.chat_rate_rupees if prof_rates else 15.0
    voice_rate = prof_rates.voice_rate_rupees if prof_rates else 25.0
    video_rate = prof_rates.video_rate_rupees if prof_rates else 35.0
    slot_fee = prof_rates.slot_appointment_fee_rupees if prof_rates else 1000.0

    return {
        "_id": legacy_id,
        "id": prof_id_str,
        "userId": user_custom_id,
        "doctorId": user_custom_id if prof.professional_type in ("psychiatrist", "doctor") else None,
        "counselorId": user_custom_id if prof.professional_type == "counselor" else None,
        "mentorId": user_custom_id if prof.professional_type == "mentor" else None,
        "coachId": user_custom_id if prof.professional_type == "business_coach" else None,
        "buddyId": user_custom_id if prof.professional_type == "buddy" else None,
        "role": prof.professional_type,
        "name": full_name,
        "firstName": first_name,
        "lastName": last_name,
        "email": user_obj.email if user_obj else "",
        "phoneNumber": user_obj.phone_number if user_obj else "",
        "qualification": prof.qualification or "",
        "designation": prof.designation or "",
        "department": prof.department or "",
        "licenseNumber": prof.license_number or "",
        "experienceYears": prof.experience_years,
        "shortBio": prof.short_bio or "",
        "consultationMode": prof.consultation_mode or "",
        "languages": prof.languages or [],
        "specializations": prof.specializations or [],
        "profilePhoto": avatar_url,
        "avatarUrl": avatar_url,
        "isApproved": prof.is_approved,
        "approvalStatus": prof.approval_status,
        "liveStatus": prof.live_status,
        "rating": prof.rating,
        "totalReviews": prof.total_reviews,
        "chatRatePerMin": chat_rate,
        "voiceRatePerMin": voice_rate,
        "videoRatePerMin": video_rate,
        "slotAppointmentFee": slot_fee,
        "createdAt": prof.created_at.isoformat() if prof.created_at else "",
        "updatedAt": prof.updated_at.isoformat() if prof.updated_at else "",
    }
