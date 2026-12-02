# NIVARA — PHASE DB-5: DOMAIN INVENTORY
## Appointments & Consultations Architecture Inspection

**Platform:** NIVARA Mental Health & Teleconsultation Ecosystem  
**Repository Root:** `D:\mha\mha\`  
**Backend:** `mental_health_backend/`  
**Assessment Date:** 20 November 2026  
**Auditor Roles:** Senior Teleconsultation Architect & Database Engineer  
**Status:** INVENTORY VERIFIED  

---

## 1. Executive Summary

This inventory audits all existing MongoDB collections, data models, routes, and client-facing interfaces governing scheduled appointments, practitioner availability, live per-minute teleconsultation sessions, and post-session patient reviews across all five NIVARA projects.

---

## 2. MongoDB Collections & Schemas Inventory

### 2.1 Collection: `appointments`
- **Primary Source File:** `app/services/appointment_routes.py`
- **Existing Document Structure:**
  ```json
  {
    "_id": "ObjectId('65f1a2b3c4d5e6f7a8b9c0d1')",
    "appointment_id": "4b684614-7221-4f11-85da-0c7f8e87ad62",
    "patientId": "MHA-P-10023",
    "doctorId": "MHA-D-40012",
    "counselorId": null,
    "startTime": "10:00 AM",
    "endTime": "10:45 AM",
    "date": "2026-11-20",
    "reasonForVisit": "Anxiety consultation and sleep disturbances",
    "status": "SCHEDULED",
    "consultationMode": "video",
    "consultationFee": 1000.0,
    "payment_status": "PAID",
    "createdAt": "ISODate('2026-11-19T10:00:00.000Z')",
    "updatedAt": "ISODate('2026-11-19T10:00:00.000Z')",
    "createdBy": {"userId": "MHA-P-10023", "role": "patient"}
  }
  ```
- **Observed Status Lifecycle:**
  `SCHEDULED` -> `CONFIRMED` -> `IN_PROGRESS` -> `COMPLETED` | `CANCELLED` | `RESCHEDULED` | `NO_SHOW`
- **Existing Concurrency Lock:**
  Redis lock key: `appointment:{doctorId}:{date}:{startTime}` with 30s timeout and 1s blocking timeout.

### 2.2 Collection: `live_sessions`
- **Primary Source File:** `app/services/live_session_routes.py`
- **Existing Document Structure:**
  ```json
  {
    "_id": "ObjectId('65f1a2b3c4d5e6f7a8b9c0d2')",
    "sessionId": "SESS-20261120-7788",
    "userId": "MHA-P-10023",
    "expertId": "MHA-D-40012",
    "expertRole": "psychiatrist",
    "sessionType": "video",
    "status": "active",
    "startTime": "ISODate('2026-11-20T10:00:00.000Z')",
    "connectedAt": "ISODate('2026-11-20T10:00:05.000Z')",
    "endTime": null,
    "durationSeconds": 300,
    "billableMinutes": 5,
    "ratePerMinute": 20.0,
    "grossAmount": 100.0,
    "expertEarnings": 85.0,
    "platformCommission": 15.0,
    "terminationReason": null,
    "channelName": "room_MHA-D-40012_MHA-P-10023"
  }
  ```
- **Observed Status Lifecycle:**
  `initiated` -> `waiting_for_expert` -> `active` -> `reconnecting` -> `completed` | `terminated` | `cancelled`
- **Real-Time Heartbeat Integration:**
  Heartbeats and live countdown timers are tracked in Redis hashes: `heartbeat:{sessionId}` with a 30s stale cleanup threshold. Chat messages are persisted in MongoDB `chat_messages`.

### 2.3 Collections: `psychiatrist_availability` & `counselor_availability`
- **Primary Source Files:** `app/services/doctor_availability_routes.py`, `app/services/counselor_availability_routes.py`
- **Document Structure:**
  ```json
  {
    "_id": "ObjectId('65f1a2b3c4d5e6f7a8b9c0d3')",
    "doctorId": "MHA-D-40012",
    "availableDays": ["Monday", "Wednesday", "Friday"],
    "slots": [
      {"startTime": "09:00", "endTime": "09:45"},
      {"startTime": "10:00", "endTime": "10:45"}
    ],
    "bufferMinutes": 15,
    "timeZone": "Asia/Kolkata"
  }
  ```

### 2.4 Collection: `reviews`
- **Primary Source File:** `app/services/review_routes.py`
- **Document Structure:**
  ```json
  {
    "_id": "ObjectId('65f1a2b3c4d5e6f7a8b9c0d4')",
    "reviewer": "MHA-P-10023",
    "reviewedId": "MHA-D-40012",
    "rating": 5.0,
    "comment": "Exceptional cognitive therapy session. Very attentive.",
    "createdAt": "ISODate('2026-11-20T10:50:00.000Z')"
  }
  ```
- **Verification Rule:** Reviewer must have completed an appointment or live consultation session with the reviewed provider before review creation is authorized.

---

## 3. Client Integration Mapping

| Project | Consumed Routes | Response Expectations |
|---|---|---|
| `mental_health_flutter/` | `/api/appointments`, `/api/listappointments`, `/api/live_sessions/start`, `/api/reviews` | Expects `appointment_id`, `patientId`, `doctorId`, camelCase keys, decimal rates |
| `mental_health_admin/` | `/api/listappointments`, `/api/appointments/{id}/status`, `/api/live_sessions/active` | Expects tabular status, provider names, filters by status and date |
| `mental_health_founder_app/`| `/api/live_sessions/expert-earnings/summary` | Expects aggregated completed session counts and GMV metrics |
| `nivara_web/` | `/api/psychiatrist_availability/{id}`, `/api/reviews` | Expects public available slots and 1-5 star ratings |

---

## 4. Conclusion & Stage 2 Transition

The inventory confirms the domain requirements for normalized PostgreSQL schemas:
1. `appointments`: Slot reservations, patient/practitioner foreign keys, fee in integer paise.
2. `consultation_sessions`: Live per-minute call sessions with duration, rate snapshots, and 85/15 split paise.
3. `professional_schedules`: Recurring availability days and slot templates.
4. `professional_ratings`: Ratings, comments, and reviewer relationships.
