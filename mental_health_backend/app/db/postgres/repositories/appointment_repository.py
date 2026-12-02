"""
app/db/postgres/repositories/appointment_repository.py — Appointment Relational Repository
==========================================================================================
ACID queries, slot reservation locking, conflict prevention, and appointment lifecycle tracking.
"""

import uuid
from datetime import datetime, date
from typing import Optional, List, Dict, Any
from sqlalchemy import select, update, and_, func, desc
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession
from app.db.postgres.models.appointments import Appointment
from app.db.postgres.models.professional_schedules import ProfessionalSchedule


class SlotConflictError(ValueError):
    """Raised when an appointment slot booking collides with an existing active booking."""
    pass


class AppointmentRepository:
    def __init__(self, session: AsyncSession):
        self.session = session

    async def check_slot_available(
        self,
        professional_id: uuid.UUID,
        appointment_date: date,
        start_time: str
    ) -> bool:
        """
        Verifies that no active (non-cancelled) appointment exists for the professional
        at the specified date and start time.
        """
        stmt = select(func.count(Appointment.id)).where(
            and_(
                Appointment.professional_id == professional_id,
                Appointment.appointment_date == appointment_date,
                Appointment.start_time == start_time,
                Appointment.status.not_in(["CANCELLED", "NO_SHOW", "COMPLETED", "REJECTED"])
            )
        )
        result = await self.session.execute(stmt)
        count = result.scalar() or 0
        return count == 0

    async def create_appointment(
        self,
        appointment_id: str,
        patient_id: uuid.UUID,
        professional_id: uuid.UUID,
        appointment_date: date,
        start_time: str,
        end_time: str,
        fee_paise: int,
        consultation_mode: str = "video",
        payment_status: str = "PENDING",
        status: str = "SCHEDULED",
        reason_for_visit: Optional[str] = None,
        notes: Optional[str] = None,
        legacy_mongo_id: Optional[str] = None
    ) -> Appointment:
        """
        Creates an authoritative appointment with conflict prevention.
        Raises SlotConflictError or ValueError if slot is already occupied.
        """
        is_available = await self.check_slot_available(professional_id, appointment_date, start_time)
        if not is_available:
            raise SlotConflictError(f"Slot {appointment_date} {start_time} is already booked for professional {professional_id}")

        appointment = Appointment(
            appointment_id=appointment_id,
            patient_id=patient_id,
            professional_id=professional_id,
            appointment_date=appointment_date,
            start_time=start_time,
            end_time=end_time,
            fee_paise=fee_paise,
            consultation_mode=consultation_mode,
            payment_status=payment_status,
            status=status,
            reason_for_visit=reason_for_visit,
            notes=notes,
            legacy_mongo_id=legacy_mongo_id
        )
        self.session.add(appointment)
        try:
            await self.session.flush()
        except IntegrityError as exc:
            err_str = str(exc).lower()
            if "uq_active_slot_booking" in err_str or "23505" in err_str or "unique constraint" in err_str:
                raise SlotConflictError(f"Slot {appointment_date} {start_time} is already booked for professional {professional_id}") from exc
            raise
        return appointment

    async def get_by_appointment_id(self, appointment_id: str) -> Optional[Appointment]:
        """Fetch appointment by business appointment ID."""
        stmt = select(Appointment).where(Appointment.appointment_id == appointment_id)
        result = await self.session.execute(stmt)
        return result.scalar_one_or_none()

    async def update_status(
        self,
        appointment_id: str,
        status: str,
        cancellation_reason: Optional[str] = None
    ) -> Optional[Appointment]:
        """Updates appointment status and optional cancellation reason."""
        values: Dict[str, Any] = {
            "status": status.upper(),
            "updated_at": datetime.utcnow()
        }
        if cancellation_reason:
            values["cancellation_reason"] = cancellation_reason

        stmt = (
            update(Appointment)
            .where(Appointment.appointment_id == appointment_id)
            .values(**values)
            .returning(Appointment)
        )
        result = await self.session.execute(stmt)
        return result.scalar_one_or_none()

    async def reschedule(
        self,
        appointment_id: str,
        new_date: date,
        new_start_time: str,
        new_end_time: str
    ) -> Optional[Appointment]:
        """Reschedules an existing appointment to a new date and time slot."""
        appointment = await self.get_by_appointment_id(appointment_id)
        if not appointment:
            return None

        is_available = await self.check_slot_available(
            appointment.professional_id,
            new_date,
            new_start_time
        )
        if not is_available:
            raise SlotConflictError(f"Target slot {new_date} {new_start_time} is already booked")

        stmt = (
            update(Appointment)
            .where(Appointment.appointment_id == appointment_id)
            .values(
                appointment_date=new_date,
                start_time=new_start_time,
                end_time=new_end_time,
                status="RESCHEDULED",
                updated_at=datetime.utcnow()
            )
            .returning(Appointment)
        )
        try:
            result = await self.session.execute(stmt)
            return result.scalar_one_or_none()
        except IntegrityError as exc:
            err_str = str(exc).lower()
            if "uq_active_slot_booking" in err_str or "23505" in err_str or "unique constraint" in err_str:
                raise SlotConflictError(f"Target slot {new_date} {new_start_time} is already booked") from exc
            raise

    async def list_patient_appointments(
        self,
        patient_id: uuid.UUID,
        status: Optional[str] = None
    ) -> List[Appointment]:
        """Lists appointments for a patient sorted by appointment date descending."""
        query = select(Appointment).where(Appointment.patient_id == patient_id)
        if status:
            query = query.where(Appointment.status == status.upper())
        query = query.order_by(desc(Appointment.appointment_date), desc(Appointment.start_time))
        result = await self.session.execute(query)
        return list(result.scalars().all())

    async def list_professional_appointments(
        self,
        professional_id: uuid.UUID,
        appointment_date: Optional[date] = None
    ) -> List[Appointment]:
        """Lists appointments for a professional."""
        query = select(Appointment).where(Appointment.professional_id == professional_id)
        if appointment_date:
            query = query.where(Appointment.appointment_date == appointment_date)
        query = query.order_by(Appointment.appointment_date, Appointment.start_time)
        result = await self.session.execute(query)
        return list(result.scalars().all())
