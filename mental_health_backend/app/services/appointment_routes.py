import logging
from fastapi import APIRouter, HTTPException, Body, Depends, Query, status
from typing import Optional
from bson import ObjectId
from app.utils.dependencies import get_current_user
from app.utils.error_response import error_response
from app.models.appointment_schemas import AppointmentCreation, AppointmentStatusEnum, ConfirmationRequest, RescheduleRequest
from datetime import datetime, time
from pymongo.errors import PyMongoError
import pymongo
from uuid import uuid4
from pytz import timezone
from app.database.mongo import appointment_collection, patient_collection, psychiatrist_collection,counselor_collection,admin_collection
from app.utils.dependencies import get_current_user,get_admin_user
from app.utils.auth_guard import require_roles
from app.utils.approval_middleware import check_professional_approval
from bson import ObjectId
from app.utils.error_response import error_response  
from app.models.appointment_schemas import AppointmentCreation,AppointmentCreationCounsolor
from datetime import datetime, timedelta

logger = logging.getLogger(__name__)
router = APIRouter(prefix="/api", tags=["Appointments"])



from app.database.redis_client import redis_manager
from redis.exceptions import LockError

@router.post("/appointments")
async def create_appointment(
    appointment: AppointmentCreation = Body(...),
    current_user: dict = Depends(require_roles(['admin',  "psychiatrist"])) 
):
    try:
        patient_exists = await patient_collection.find_one({"patientId": appointment.patientId})
        if not patient_exists:
            return error_response(404, "Patient does not exist.", "Not Found", ["patientId invalid"])

        psychiatrist_exists = await psychiatrist_collection.find_one({"psychiatristId": appointment.doctorId})
        if not psychiatrist_exists:
            return error_response(404, "Psychiatrist does not exist.", "Not Found", ["psychiatristId invalid"])

        # REDIS LOCKING: Prevent concurrent booking
        redis = await redis_manager.get_client()
        lock_key = f"appointment:{appointment.doctorId}:{appointment.date}:{appointment.startTime}"
        
        # Try to acquire the lock
        # If we can't get it, someone else is booking this exact slot right now
        lock = None
        if redis:
            try:
                lock = redis.lock(lock_key, timeout=30, blocking_timeout=1)
                acquired = await lock.acquire()
                if not acquired:
                    return error_response(409, "Slot is currently being booked by someone else.", "Conflict", ["Slot locked"])
            except Exception:
                lock = None
            
        appointment_id = str(uuid4())
        status_value = appointment.status.value if hasattr(appointment.status, "value") else str(appointment.status)
        status_value = status_value.upper() if isinstance(status_value, str) else status_value

        appointment_data = {
            "appointment_id": appointment_id,
            "patientId": appointment.patientId,
            "doctorId": appointment.doctorId,
            #"timeSlot": appointment.timeSlot,
            "startTime": appointment.startTime,
            "endTime": appointment.endTime,
            "date": appointment.date,
            "reasonForVisit": appointment.reasonForVisit,
            "status": status_value,
            "consultationMode": appointment.consultationMode.value,  # ✅ store mode
            "createdAt": datetime.now(timezone("Asia/Kolkata")),
            "updatedAt": datetime.now(timezone("Asia/Kolkata")),
            "createdBy": {
                "userId": current_user.get("userId"),
                "role": current_user.get("role")
            },
            "updatedBy": None
        }
        result = await appointment_collection.insert_one(appointment_data)

        if not result.acknowledged:
            return error_response(500, "Failed to create appointment", "Database Error", [])

        # Durable MongoDB Outbox + Reliable shadow dual-write to PostgreSQL
        try:
            from app.db.mongo_outbox import mongo_outbox_manager
            await mongo_outbox_manager.enqueue_event(
                event_type="appointment.created",
                aggregate_type="appointment",
                aggregate_id=appointment_id,
                payload=appointment_data
            )
        except Exception as outbox_err:
            logger.warning(f"[AppointmentAPI] Mongo outbox enqueue warning for appointment {appointment_id}: {outbox_err}")

        try:
            from app.db.dual_write.sync_manager import dual_write_manager
            await dual_write_manager.sync_appointment_created(appointment_data, mongo_id=str(result.inserted_id))
        except Exception as sync_err:
            logger.warning(f"[AppointmentAPI] Shadow sync warning for appointment {appointment_id}: {sync_err}")

        created_doc = await appointment_collection.find_one({"_id": result.inserted_id})
        if created_doc and isinstance(created_doc.get("date"), datetime):
            india_tz = timezone("Asia/Kolkata")
            created_doc["date"] = created_doc["date"].astimezone(india_tz).strftime("%Y-%m-%d %I:%M %p")
        created_doc["_id"] = str(created_doc["_id"])

        return {
            "message": "Appointment created successfully",
            "appointment_id": appointment_id,
            "details": created_doc
        }

    except (pymongo.errors.DuplicateKeyError, Exception) as e:
        from app.db.postgres.repositories.appointment_repository import SlotConflictError
        if isinstance(e, (pymongo.errors.DuplicateKeyError, SlotConflictError)):
            return error_response(409, "This slot has already been booked.", "Conflict", ["SLOT_ALREADY_BOOKED"])
        if isinstance(e, PyMongoError):
            return error_response(500, "Database error", str(e), [])
        return error_response(500, "Unexpected error", str(e), [])
    finally:
        # Release the lock if we acquired it
        if 'lock' in locals() and lock:
            try:
                if await lock.owned():
                    await lock.release()
            except Exception:
                pass
    

@router.post("/appointments-counselor")
async def create_counselor_appointment(
    appointment: AppointmentCreationCounsolor = Body(...),
    current_user: dict = Depends(require_roles(['admin', "counselor"])) 
):
    try:
        # ✅ Check if patient exists
        patient_exists = await patient_collection.find_one({"patientId": appointment.patientId})
        if not patient_exists:
            return error_response(404, "Patient does not exist.", "Not Found", ["patientId invalid"])

        # Make sure this field matches your DB schema
        counselor_exists = await counselor_collection.find_one({"counselorId": appointment.counselorId})

        if not counselor_exists:
            return error_response(404, "Counselor does not exist.", "Not Found", ["counselorId invalid"])

        appointment_id = str(uuid4())

        # ✅ Normalize status
        status_value = appointment.status.upper() if isinstance(appointment.status, str) else str(appointment.status)

        # ✅ Prepare appointment data
        appointment_data = {
            "appointment_id": appointment_id,
            "patientId": appointment.patientId,
            "counselorId": appointment.counselorId,
            #"timeSlot": appointment.timeSlot,
            "startTime": appointment.startTime,
            "endTime": appointment.endTime,
            "date": appointment.date,
            "reasonForVisit": appointment.reasonForVisit,
            "status": status_value,
            "createdAt": datetime.now(timezone("Asia/Kolkata")),
            "updatedAt": datetime.now(timezone("Asia/Kolkata")),
            "createdBy": {
                "userId": current_user.get("userId"),
                "role": current_user.get("role")
            },
            "updatedBy": None
        }

        # ── PHASE 5: Redis lock — same pattern as psychiatrist booking ──────────
        redis = await redis_manager.get_client()
        lock_key = f"appointment:{appointment.counselorId}:{appointment.date}:{appointment.startTime}"
        lock = None

        try:
            if redis:
                lock = redis.lock(lock_key, timeout=30, blocking_timeout=1)
                acquired = await lock.acquire()
                if not acquired:
                    return error_response(409, "Slot is currently being booked by someone else.", "Conflict", ["Slot locked"])
            # If Redis is unavailable, fall through — Mongo unique index is the safety net.

            # ✅ Insert into DB (unique index will reject duplicates atomically)
            result = await appointment_collection.insert_one(appointment_data)
            if not result.acknowledged:
                return error_response(500, "Failed to create appointment", "Database Error", [])

            # Durable MongoDB Outbox + Reliable shadow dual-write to PostgreSQL
            try:
                from app.db.mongo_outbox import mongo_outbox_manager
                await mongo_outbox_manager.enqueue_event(
                    event_type="appointment.created",
                    aggregate_type="appointment",
                    aggregate_id=appointment_id,
                    payload=appointment_data
                )
            except Exception as outbox_err:
                logger.warning(f"[AppointmentAPI] Counselor outbox enqueue warning for {appointment_id}: {outbox_err}")

            try:
                from app.db.dual_write.sync_manager import dual_write_manager
                # Map counselorId to doctorId for unified sync
                sync_payload = dict(appointment_data)
                sync_payload["doctorId"] = appointment.counselorId
                await dual_write_manager.sync_appointment_created(sync_payload, mongo_id=str(result.inserted_id))
            except Exception as sync_err:
                logger.warning(f"[AppointmentAPI] Counselor shadow sync warning: {sync_err}")

        finally:
            if lock:
                try:
                    if await lock.owned():
                        await lock.release()
                except Exception:
                    pass

        # ✅ Fetch back the created document
        created_doc = await appointment_collection.find_one({"_id": result.inserted_id})
        if created_doc and isinstance(created_doc.get("date"), datetime):
            india_tz = timezone("Asia/Kolkata")
            created_doc["date"] = created_doc["date"].astimezone(india_tz).strftime("%Y-%m-%d %I:%M %p")
        created_doc["_id"] = str(created_doc["_id"])

        return {
            "message": "Counselor appointment created successfully",
            "appointment_id": appointment_id,
            "details": created_doc
        }

    except pymongo.errors.DuplicateKeyError:
        return error_response(409, "This slot has already been booked.", "Conflict", ["Duplicate booking"])
    except PyMongoError as e:
        return error_response(500, "Database error", str(e), [])
    except Exception as e:
        return error_response(500, "Unexpected error", str(e), [])


# from fastapi import APIRouter, Body, Depends, HTTPException
# from pymongo.errors import PyMongoError
# from uuid import uuid4
# from datetime import datetime
# from pytz import timezone

# from app.database.mongo import patient_collection, counsellor_collection, appointment_collection
# from app.models.appointment_schemas import AppointmentCreationCounselor
# from app.utils.auth_guard import require_roles
from app.utils.approval_middleware import check_professional_approval
from app.utils.error_response import error_response


# # ✅ Helper for structured error response
# def error_response(status_code: int, message: str, errors: list = None):
#     return HTTPException(
#         status_code=status_code,
#         detail={
#             "message": message,
#             "errors": errors or []
#         }
#     )

# @router.post("/appointments/counselor/")
# async def create_counselor_appointment(
#     appointment: AppointmentCreationCounselor = Body(...),
#     current_user: dict = Depends(require_roles(['admin', 'counselor']))
# ):
#     try:
#         # Normalize patientId and counselorId if sent as {value, label}
#         patientId = appointment.patientId["value"] if isinstance(appointment.patientId, dict) else appointment.patientId
#         counselorId = appointment.counselorId["value"] if isinstance(appointment.counselorId, dict) else appointment.counselorId

#         # Check patient exists
#         patient_exists = await patient_collection.find_one({"patientId": patientId})
#         if not patient_exists:
#             raise error_response(404, "Patient does not exist.", ["patientId invalid"])

#         # Check counselor exists
#         counselor_exists = await counsellor_collection.find_one({"counselorId": counselorId})
#         if not counselor_exists:
#             raise error_response(404, "Counselor does not exist.", ["counselorId invalid"])

#         appointment_id = str(uuid4())

#         # Prepare appointment data
#         appointment_data = {
#             "appointment_id": appointment_id,
#             "patientId": patientId,
#             "counselorId": counselorId,
#             "timeSlot": appointment.timeSlot,
#             "date": appointment.date,
#             "reasonForVisit": appointment.reasonForVisit,
#             "status": appointment.status.upper() if isinstance(appointment.status, str) else str(appointment.status),
#             "createdAt": datetime.now(timezone("Asia/Kolkata")),
#             "updatedAt": datetime.now(timezone("Asia/Kolkata")),
#             "createdBy": {
#                 "userId": current_user.get("userId"),
#                 "role": current_user.get("role")
#             },
#             "updatedBy": None
#         }

#         # Insert into DB
#         result = await appointment_collection.insert_one(appointment_data)
#         if not result.acknowledged:
#             raise error_response(500, "Failed to create appointment")

#         created_doc = await appointment_collection.find_one({"_id": result.inserted_id})
#         if created_doc and isinstance(created_doc.get("date"), datetime):
#             india_tz = timezone("Asia/Kolkata")
#             created_doc["date"] = created_doc["date"].astimezone(india_tz).strftime("%Y-%m-%d %I:%M %p")
#         created_doc["_id"] = str(created_doc["_id"])

#         return {
#             "message": "Counselor appointment created successfully",
#             "appointment_id": appointment_id,
#             "details": created_doc
#         }

#     except PyMongoError as e:
#         raise error_response(500, "Database error", [str(e)])
#     except Exception as e:
#         raise error_response(500, "Unexpected error", [str(e)])

# @router.post("/appointments-counselor")
# async def create_appointment_counselor(
#     appointment: AppointmentCreationCounselor = Body(...),
#     current_user: dict = Depends(require_roles(['admin', "counselor", "doctor"])) 
# ):
#     try:
#         patient_exists = await patient_collection.find_one({"patientId": appointment.patientId})
#         if not patient_exists:
#             return error_response(404, "Patient does not exist.", "Not Found", ["patientId invalid"])

#         # Make sure this field matches your DB schema
#         counselor_exists = await counsellor_collection.find_one({"counselorId": appointment.counselorId})
#         if not counselor_exists:
#             return error_response(404, "Counselor does not exist.", "Not Found", ["counselorId invalid"])

#         appointment_id = str(uuid4())

#         status_value = appointment.status.value if hasattr(appointment.status, "value") else str(appointment.status)
#         status_value = status_value.upper() if isinstance(status_value, str) else status_value

#         appointment_data = {
#             "appointment_id": appointment_id,
#             "patientId": appointment.patientId,
#             "counselorId": appointment.counselorId,
#             "timeSlot": appointment.timeSlot,
#             "date": appointment.date,
#             "reasonForVisit": appointment.reasonForVisit,
#             "status": status_value,
#             "createdAt": datetime.now(timezone("Asia/Kolkata")),
#             "updatedAt": datetime.now(timezone("Asia/Kolkata")),
#             "createdBy": {
#                 "userId": current_user.get("userId"),
#                 "role": current_user.get("role")
#             },
#             "updatedBy": None
#         }

#         result = await appointment_collection.insert_one(appointment_data)

#         if not result.acknowledged:
#             return error_response(500, "Failed to create appointment", "Database Error", [])

#         created_doc = await appointment_collection.find_one({"_id": result.inserted_id})
#         if created_doc and isinstance(created_doc.get("date"), datetime):
#             india_tz = timezone("Asia/Kolkata")
#             created_doc["date"] = created_doc["date"].astimezone(india_tz).strftime("%Y-%m-%d %I:%M %p")
#         created_doc["_id"] = str(created_doc["_id"])

#         return {
#             "message": "Appointment created successfully",
#             "appointment_id": appointment_id,
#             "details": created_doc
#         }

#     except PyMongoError as e:
#         return error_response(500, "Database error", str(e), [])
#     except Exception as e:
#         return error_response(500, "Unexpected error", str(e), [])


def _caller_identity_set(current_user: dict) -> set[str]:
    """Collect all canonical IDs belonging to the authenticated caller."""
    ids: set[str] = set()
    for source in (current_user, current_user.get("db_user") or {}):
        if not isinstance(source, dict):
            continue
        for key in ("userId", "roleUserId", "patientId", "doctorId", "counselorId", "psychiatristId", "mentorId", "buddyId", "_id"):
            val = source.get(key)
            if val:
                ids.add(str(val))
    return ids


def _ensure_appointment_access(appointment: dict, current_user: dict, *, allow_patient: bool = True) -> None:
    """Enforce appointment participant ownership or admin authorization."""
    role = (current_user.get("role") or "").lower()
    if role == "admin":
        return
    caller_ids = _caller_identity_set(current_user)
    allowed_fields = ["doctorId", "counselorId", "psychiatristId", "mentorId", "buddyId", "professionalId"]
    if allow_patient:
        allowed_fields.append("patientId")
    participant_ids = {str(appointment.get(f)) for f in allowed_fields if appointment.get(f)}
    if not (caller_ids & participant_ids):
        raise HTTPException(status_code=403, detail="Not authorized to access or modify this appointment")


@router.get("/appointment/{appointment_id}")
async def get_appointment_by_id(
    appointment_id: str,
    current_user: dict = Depends(require_roles(['admin', "counselor", "psychiatrist","user"]))
):
    try:
        appointment = await appointment_collection.find_one({"appointment_id": appointment_id})
        if not appointment:
            return error_response(404, "Appointment not found.", "Not Found", [])

        _ensure_appointment_access(appointment, current_user, allow_patient=True)

        patient = await patient_collection.find_one({"patientId": appointment.get("patientId")})
        print(f"Patient data: {patient}")
        doctor = await psychiatrist_collection.find_one({"doctorId": appointment.get("doctorId")})
        print(f"Doctor data: {doctor}")

        india_tz = timezone("Asia/Kolkata")
        formatted_date = (
            appointment["date"].astimezone(india_tz).strftime("%Y-%m-%d %I:%M %p")
            if isinstance(appointment["date"], datetime)
            else str(appointment["date"])
        )

        return {
            "id": str(appointment["_id"]),
            "patientName": f"{patient.get('firstName', '')} {patient.get('lastName', '')}".strip() if patient else None,
            "doctorName": f"{doctor.get('firstName','')} {doctor.get('lastName','')}".strip() if doctor else None,
            #"timeSlot": appointment.get("timeSlot"),
            "startTime": appointment.get("startTime"),
            "endTime": appointment.get("endTime"),
            "date": formatted_date,
            "status": appointment.get("status")
        }

    except HTTPException:
        raise
    except PyMongoError as e:
        return error_response(500, "Database error", str(e), [])
    except Exception as e:
        return error_response(500, "Unexpected error", str(e), [])
    
@router.post("/appointments-counsolor")
async def create_appointment_counselor(
    appointment: AppointmentCreationCounsolor = Body(...),
    current_user: dict = Depends(require_roles(['admin', "counselor", "psychiatrist","user"])) 
):
    try:
        patient_exists = await patient_collection.find_one({"patientId": appointment.patientId})
        if not patient_exists:
            return error_response(404, "Patient does not exist.", "Not Found", ["patientId invalid"])

        # Make sure this field matches your DB schema
        counselor_exists = await counselor_collection.find_one({"counselorId": appointment.counselorId})
        if not counselor_exists:
            return error_response(404, "Counselor does not exist.", "Not Found", ["counselorId invalid"])

        appointment_id = str(uuid4())

        status_value = appointment.status.value if hasattr(appointment.status, "value") else str(appointment.status)
        status_value = status_value.upper() if isinstance(status_value, str) else status_value

        appointment_data = {
            "appointment_id": appointment_id,
            "patientId": appointment.patientId,
            "counselorId": appointment.counselorId,
            #"timeSlot": appointment.timeSlot,
            "startTime": appointment.startTime,
            "endTime": appointment.endTime,
            "date": appointment.date,
            "reasonForVisit": appointment.reasonForVisit,
            "status": status_value,
            "createdAt": datetime.now(timezone("Asia/Kolkata")),
            "updatedAt": datetime.now(timezone("Asia/Kolkata")),
            "createdBy": {
                "userId": current_user.get("userId"),
                "role": current_user.get("role")
            },
            "updatedBy": None
        }

        # REDIS LOCKING: Prevent concurrent booking
        redis = await redis_manager.get_client()
        lock_key = f"appointment:{appointment.counselorId}:{appointment.date}:{appointment.startTime}"
        lock = None
        
        try:
            if redis:
                lock = redis.lock(lock_key, timeout=30, blocking_timeout=1)
                acquired = await lock.acquire()
                if not acquired:
                    return error_response(409, "Slot is currently being booked by someone else.", "Conflict", ["Slot locked"])

            result = await appointment_collection.insert_one(appointment_data)

            if not result.acknowledged:
                return error_response(500, "Failed to create appointment", "Database Error", [])

        finally:
            # Release the lock if we acquired it
            if lock:
                try:
                    if await lock.owned():
                        await lock.release()
                except Exception:
                    pass

        created_doc = await appointment_collection.find_one({"_id": result.inserted_id})
        if created_doc and isinstance(created_doc.get("date"), datetime):
            india_tz = timezone("Asia/Kolkata")
            created_doc["date"] = created_doc["date"].astimezone(india_tz).strftime("%Y-%m-%d %I:%M %p")
        created_doc["_id"] = str(created_doc["_id"])

        return {
            "message": "Appointment created successfully",
            "appointment_id": appointment_id,
            "details": created_doc
        }

    except pymongo.errors.DuplicateKeyError:
        return error_response(409, "This slot has already been booked.", "Conflict", ["Duplicate booking"])
    except PyMongoError as e:
        return error_response(500, "Database error", str(e), [])
    except Exception as e:
        return error_response(500, "Unexpected error", str(e), [])


def convert_objectid(doc):
    """Recursively convert ObjectId fields to str in nested dicts/lists."""
    if isinstance(doc, dict):
        return {k: convert_objectid(v) for k, v in doc.items()}
    elif isinstance(doc, list):
        return [convert_objectid(i) for i in doc]
    elif isinstance(doc, ObjectId):
        return str(doc)
    return doc


@router.get("/listappointments")
async def list_appointments(
    status_filter: Optional[str] = Query(None),
    start_date: Optional[str] = Query(None),   # YYYY-MM-DD or ISO
    end_date: Optional[str] = Query(None),
    creator_id: Optional[str] = Query(None),
    creator_role: Optional[str] = Query(None),
    mode: Optional[str] = Query(None),
    current_user: dict = Depends(get_current_user),
):
    try:
        match_stage = {}

        # Role and ids from token
        role = (current_user.get("role") or "").lower()
        user_id = current_user.get("userId")          # MongoDB user _id string
        role_user_id = current_user.get("roleUserId") # e.g., MHA-Dxxx / MHA-Cxxx / MHA-Pxxx

        print("current_user:", {"role": role, "userId": user_id, "roleUserId": role_user_id})

        # Role-based filtering
        if role == "admin":
            if creator_id:
                match_stage["createdBy.userId"] = creator_id
            if creator_role:
                match_stage["createdBy.role"] = creator_role

        elif role == "psychiatrist":
            match_stage["$or"] = [
                {"doctorId": role_user_id},         # assigned to this psychiatrist
                {"createdBy.userId": user_id}       # created by this psychiatrist
            ]

        elif role == "counselor":
            match_stage["$or"] = [
                {"counselorId": role_user_id},
                {"createdBy.userId": user_id}
            ]

        elif role == "user":  # patient
            pid = role_user_id or user_id
            match_stage["patientId"] = pid

        else:
            return error_response(
                status_code=status.HTTP_403_FORBIDDEN,
                message="Unauthorized role",
                errors="Invalid role"
            )

        # Other filters
        if status_filter:
            match_stage["status"] = status_filter.upper()

        # Date filter
        try:
            if start_date:
                if len(start_date) == 10:  # YYYY-MM-DD
                    start_date = datetime.strptime(start_date, "%Y-%m-%d")
                else:
                    start_date = datetime.fromisoformat(start_date.replace("Z", "+00:00"))

            if end_date:
                if len(end_date) == 10:  # YYYY-MM-DD
                    end_date = datetime.strptime(end_date, "%Y-%m-%d") + timedelta(days=1)
                else:
                    end_date = datetime.fromisoformat(end_date.replace("Z", "+00:00"))

            if start_date and end_date:
                match_stage["date"] = {"$gte": start_date, "$lt": end_date}
            elif start_date:
                match_stage["date"] = {"$gte": start_date}
            elif end_date:
                match_stage["date"] = {"$lt": end_date}

        except Exception:
            return error_response(
                status_code=status.HTTP_400_BAD_REQUEST,
                message="Invalid date format. Use YYYY-MM-DD or ISO 8601",
                error="Date parsing failed"
            )

        if mode:
            match_stage["consultationMode"] = mode.lower()

        print("Match filter:", match_stage)

        # Final aggregation pipeline
        pipeline = [
            {"$match": match_stage},

            # Join patient details
            {"$lookup": {
                "from": patient_collection.name,
                "localField": "patientId",
                "foreignField": "patientId",
                "as": "patientInfo"
            }},
            {"$unwind": {"path": "$patientInfo", "preserveNullAndEmptyArrays": True}},

            # Join doctor details
            {"$lookup": {
                "from": psychiatrist_collection.name,
                "localField": "doctorId",
                "foreignField": "doctorId",
                "as": "doctorInfo"
            }},
            {"$unwind": {"path": "$doctorInfo", "preserveNullAndEmptyArrays": True}},

            # Join counselor details
            {"$lookup": {
                "from": counselor_collection.name,
                "localField": "counselorId",
                "foreignField": "counselorId",
                "as": "counselorInfo"
            }},
            {"$unwind": {"path": "$counselorInfo", "preserveNullAndEmptyArrays": True}},

            # --- NEW STAGES FOR CREATOR INFO ---
            # Join creator's info from the doctor collection.
            {"$addFields": {
                "createdBy.userId_obj": { "$toObjectId": "$createdBy.userId" }
            }},

            # Join creator's info from the doctor collection
            {"$lookup": {
                "from": psychiatrist_collection.name,
                "localField": "createdBy.userId_obj",
                "foreignField": "_id",
                "as": "creatorDoctor"
            }},
            {"$unwind": {"path": "$creatorDoctor", "preserveNullAndEmptyArrays": True}},

            # Join creator's info from the counselor collection
            {"$lookup": {
                "from": counselor_collection.name,
                "localField": "createdBy.userId_obj",
                "foreignField": "_id",
                "as": "creatorCounselor"
            }},
            {"$unwind": {"path": "$creatorCounselor", "preserveNullAndEmptyArrays": True}},

            # Join creator's info from the admin collection
            {"$lookup": {
                "from": admin_collection.name,
                "localField": "createdBy.userId_obj",
                "foreignField": "_id",
                "as": "creatorAdmin"
            }},
            {"$unwind": {"path": "$creatorAdmin", "preserveNullAndEmptyArrays": True}},


            # Shape final projection
            {"$project": {
                "_id": 1,
                "appointment_id": 1,
                "patientId": 1,
                "doctorId": 1,
                "counselorId": 1,
                #"timeSlot": 1,
                "startTime": 1,
                "endTime": 1,
                "date": 1,
                "reasonForVisit": 1,
                "status": 1,
                "consultationMode": 1,
                "createdAt": 1,
                "updatedAt": 1,
                # "createdBy": 1,   # keep as audit info (not joined)
                "createdBy": {
                    "userId": "$createdBy.userId",
                    "role": "$createdBy.role",
                    "firstName": {"$ifNull": ["$creatorDoctor.firstName", "$creatorCounselor.firstName", "$creatorAdmin.firstName"]},
                    "lastName": {"$ifNull": ["$creatorDoctor.lastName", "$creatorCounselor.lastName", "$creatorAdmin.lastName"]},
                    "email": {"$ifNull": ["$creatorDoctor.email", "$creatorCounselor.email", "$creatorAdmin.email"]},
                    "phoneNumber": {"$ifNull": ["$creatorDoctor.phoneNumber", "$creatorCounselor.phoneNumber", "$creatorAdmin.phoneNumber"]},
                    "profilePhoto": {"$ifNull": ["$creatorDoctor.profilePhoto", "$creatorCounselor.profilePhoto", "$creatorAdmin.profilePhoto"]}
                },
                "patient": {
                    "patientId": "$patientInfo.patientId",
                    "firstName": "$patientInfo.firstName",
                    "lastName": "$patientInfo.lastName",
                    "email": "$patientInfo.email",
                    "phoneNumber": "$patientInfo.phoneNumber",
                    "profilePhoto": "$patientInfo.profilePhoto"
                },
                "psychiatrist": {
                    "psychiatristId": "$doctorInfo.psychiatristId",
                    "firstName": "$doctorInfo.firstName",
                    "lastName": "$doctorInfo.lastName",
                    "email": "$doctorInfo.email",
                    "phoneNumber": "$doctorInfo.phoneNumber",
                    "profilePhoto": "$doctorInfo.profilePhoto"
                },
                "counselor": {
                    "counselorId": "$counselorInfo.counselorId",
                    "firstName": "$counselorInfo.firstName",
                    "lastName": "$counselorInfo.lastName",
                    "email": "$counselorInfo.email",
                    "phoneNumber": "$counselorInfo.phoneNumber",
                    "profilePhoto": "$counselorInfo.profilePhoto"
                }
            }},

            {"$unset": ["patientInfo", "doctorInfo", "counselorInfo", "creatorDoctor", "creatorCounselor", "creatorAdmin", "createdBy.userId_obj"]}
        ]

        appointments = await appointment_collection.aggregate(pipeline).to_list(length=None)
        appointments = convert_objectid(appointments)

        total_appointments = len(appointments)
        completed = sum(1 for a in appointments if a.get("status") == "COMPLETED")
        pending = sum(1 for a in appointments if a.get("status") == "PENDING")
        cancelled = sum(1 for a in appointments if a.get("status") == "CANCELLED")
        rescheduled = sum(1 for a in appointments if a.get("status") == "RESCHEDULED")

        return {
            "success": True,
            "count": total_appointments,
            "completed": completed,
            "pending": pending,
            "cancelled": cancelled,
            "rescheduled":rescheduled,
            "data": appointments
        }

    except Exception as e:
        return error_response(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            message="Failed to fetch appointments",
            error=str(e)
        )







# @router.post("/appointments/confirm")
# async def confirm_appointment(
#     req: ConfirmationRequest
#     # current_user: dict = Depends(require_roles(['admin', "counselor", "doctor"]))
# ):
#     try:
#         if not req.appointmentId or not req.status:
#             return error_response(422, "Validation failed", "Missing fields", ["Appointment ID and status are required."])

#         result = await appointment_collection.update_one(
#             {"appointment_id": req.appointmentId},
#             {"$set": {"status": req.status}}
#         )

#         if result.modified_count == 0:
#             return error_response(404, "Appointment not found or already updated", "Not Found", [])

#         return {"message": f"Appointment {req.status.lower()} successfully."}

#     except PyMongoError as e:
#         return error_response(500, "Database error", str(e), [])
#     except Exception as e:
#         return error_response(500, "Unexpected error", str(e), [])





@router.put("/appointments/{appointment_id}/status")
async def update_status(
    appointment_id: str,
    status: str = Query(..., description="Status must be one of 'pending', 'cancelled', 'completed'"),
    current_user: dict = Depends(require_roles(['admin', "counselor", "psychiatrist"])),
    _: dict = Depends(check_professional_approval),
):
    try:
        normalized_status = status.upper() 
        
        if normalized_status not in ['PENDING', 'CANCELLED', 'COMPLETED']:
            return error_response(400, "Invalid status", "Status must be one of 'pending', 'cancelled', 'completed'", [])

        existing_appt = await appointment_collection.find_one({"appointment_id": appointment_id})
        if not existing_appt:
            return error_response(404, "Appointment not found", "Not Found", [])
        _ensure_appointment_access(existing_appt, current_user, allow_patient=False)

        result = await appointment_collection.update_one(
            {"appointment_id": appointment_id},
            {"$set": {
                "status": normalized_status,
                "updatedAt": datetime.now(timezone("Asia/Kolkata")),
                "updatedBy": {
                    "userId": current_user.get("userId"),
                    "role": current_user.get("role")
                }
            }}
        )

        if result.matched_count == 0:
            return error_response(404, "Appointment not found", "Not Found", [])

        # Reliable shadow dual-write status update to PostgreSQL
        try:
            from app.db.dual_write.sync_manager import dual_write_manager
            await dual_write_manager.sync_appointment_status(appointment_id, normalized_status)
        except Exception as sync_err:
            logger.warning(f"[AppointmentAPI] Status shadow sync warning for {appointment_id}: {sync_err}")

        return {
            "success": True,
            "status": 200,
            "message": "Appointment status updated successfully",
            "data": {
                "appointment_id": appointment_id,
                "new_status": normalized_status
            }
        }

    except HTTPException:
        raise
    except PyMongoError as e:
        return error_response(500, "Database error", str(e), [])
    except Exception as e:
        return error_response(500, "Unexpected error", str(e), [])

@router.put("/appointments/{appointment_id}/reschedule")
async def reschedule_appointment(
    appointment_id: str,
    req: RescheduleRequest,
    current_user: dict = Depends(require_roles(['admin', "counselor", "psychiatrist", "doctor", "user"]))
):
    try:
        appointment = await appointment_collection.find_one({"appointment_id": appointment_id})
        if not appointment:
            return error_response(404, "Appointment not found", "Not Found", [])

        _ensure_appointment_access(appointment, current_user, allow_patient=True)

        new_datetime = datetime.combine(req.newDate, time.min)

        prof_id = appointment.get("doctorId") or appointment.get("counselorId")
        if prof_id:
            conflict = await appointment_collection.find_one({
                "appointment_id": {"$ne": appointment_id},
                "$or": [{"doctorId": prof_id}, {"counselorId": prof_id}],
                "date": new_datetime,
                "startTime": req.newStartTime,
                "status": {"$nin": ["CANCELLED", "COMPLETED"]},
            })
            if conflict:
                return error_response(409, "Slot already booked", "Conflict", [])

        updated_fields = {
            "date": new_datetime,
            "startTime": req.newStartTime,
            "endTime": req.newEndTime,
            "status": "RESCHEDULED",
            "updatedAt": datetime.now(timezone("Asia/Kolkata")),
        }

        result = await appointment_collection.update_one(
            {"appointment_id": appointment_id},
            {"$set": updated_fields}
        )

        if result.modified_count == 0:
            return error_response(400, "Appointment not updated.", "Update Failed", [])

        try:
            from app.db.dual_write.sync_manager import dual_write_manager
            await dual_write_manager.sync_appointment_status(appointment_id, "RESCHEDULED")
        except Exception as sync_err:
            logger.warning(f"[AppointmentAPI] Reschedule shadow sync warning for {appointment_id}: {sync_err}")

        return {
            "message": "Appointment rescheduled successfully",
            "appointment_id": appointment_id,
            "new_date": new_datetime.strftime("%Y-%m-%d"),
            "new_startTime": req.newStartTime,
            "new_endTime": req.newEndTime
        }

    except HTTPException:
        raise
    except PyMongoError as e:
        return error_response(500, "Database error", str(e), [])
    except Exception as e:
        return error_response(500, "Unexpected error", str(e), [])


@router.delete("/appointments/{appointment_id}")
async def delete_appointment(
    appointment_id: str,
    current_user: dict = Depends(require_roles(['admin', "counselor", "psychiatrist", "doctor", "user"]))
):
    try:
        appointment = await appointment_collection.find_one({"appointment_id": appointment_id})
        if not appointment:
            return error_response(404, "Appointment not found", "Not Found", [])

        _ensure_appointment_access(appointment, current_user, allow_patient=True)

        result = await appointment_collection.delete_one({"appointment_id": appointment_id})
        if result.deleted_count == 0:
            return error_response(404, "Appointment not found", "Not Found", [])

        return {"message": "Appointment deleted"}

    except HTTPException:
        raise
    except PyMongoError as e:
        return error_response(500, "Database error", str(e), [])
    except Exception as e:
        return error_response(500, "Unexpected error", str(e), [])
