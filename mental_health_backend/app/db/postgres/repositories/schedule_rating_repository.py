"""
app/db/postgres/repositories/schedule_rating_repository.py — Schedules & Ratings Repository
============================================================================================
Manages practitioner weekly schedules and verified patient ratings/reviews.
"""

import uuid
from typing import Optional, List, Dict, Any
from sqlalchemy import select, update, delete, func, desc
from sqlalchemy.ext.asyncio import AsyncSession
from app.db.postgres.models.professional_schedules import ProfessionalSchedule
from app.db.postgres.models.professional_ratings import ProfessionalRating

class ScheduleRatingRepository:
    def __init__(self, session: AsyncSession):
        self.session = session

    # ── Weekly Schedules ───────────────────────────────────────────────────────

    async def get_professional_schedules(self, professional_id: uuid.UUID) -> List[ProfessionalSchedule]:
        """Fetch all active schedule templates for a professional."""
        stmt = (
            select(ProfessionalSchedule)
            .where(
                ProfessionalSchedule.professional_id == professional_id,
                ProfessionalSchedule.is_active == True
            )
            .order_by(ProfessionalSchedule.day_of_week, ProfessionalSchedule.start_time)
        )
        result = await self.session.execute(stmt)
        return list(result.scalars().all())

    async def upsert_schedule_day(
        self,
        professional_id: uuid.UUID,
        day_of_week: str,
        start_time: str,
        end_time: str,
        slot_duration_minutes: int = 45,
        buffer_minutes: int = 15
    ) -> ProfessionalSchedule:
        """Adds or updates a weekly recurring availability slot."""
        stmt = select(ProfessionalSchedule).where(
            ProfessionalSchedule.professional_id == professional_id,
            ProfessionalSchedule.day_of_week == day_of_week,
            ProfessionalSchedule.start_time == start_time
        )
        result = await self.session.execute(stmt)
        schedule = result.scalar_one_or_none()

        if schedule:
            schedule.end_time = end_time
            schedule.slot_duration_minutes = slot_duration_minutes
            schedule.buffer_minutes = buffer_minutes
            schedule.is_active = True
        else:
            schedule = ProfessionalSchedule(
                professional_id=professional_id,
                day_of_week=day_of_week,
                start_time=start_time,
                end_time=end_time,
                slot_duration_minutes=slot_duration_minutes,
                buffer_minutes=buffer_minutes,
                is_active=True
            )
            self.session.add(schedule)

        await self.session.flush()
        return schedule

    # ── Ratings & Reviews ──────────────────────────────────────────────────────

    async def create_rating(
        self,
        patient_id: uuid.UUID,
        professional_id: uuid.UUID,
        rating: float,
        review_text: Optional[str] = None,
        appointment_id: Optional[uuid.UUID] = None,
        session_id: Optional[uuid.UUID] = None,
        legacy_mongo_id: Optional[str] = None,
        is_verified: bool = True
    ) -> ProfessionalRating:
        """Records a verified patient rating and review."""
        if not (1.0 <= rating <= 5.0):
            raise ValueError("Rating score must be between 1.0 and 5.0")

        rating_obj = ProfessionalRating(
            patient_id=patient_id,
            professional_id=professional_id,
            appointment_id=appointment_id,
            session_id=session_id,
            rating=rating,
            review_text=review_text,
            is_verified=is_verified,
            legacy_mongo_id=legacy_mongo_id
        )
        self.session.add(rating_obj)
        await self.session.flush()
        return rating_obj

    async def get_professional_average_rating(self, professional_id: uuid.UUID) -> Dict[str, Any]:
        """Calculates average rating score and review count for a professional."""
        stmt = (
            select(
                func.avg(ProfessionalRating.rating).label("avg_rating"),
                func.count(ProfessionalRating.id).label("total_reviews")
            )
            .where(
                ProfessionalRating.professional_id == professional_id,
                ProfessionalRating.is_verified == True
            )
        )
        result = await self.session.execute(stmt)
        row = result.first()
        avg_score = float(row.avg_rating) if row and row.avg_rating is not None else 0.0
        total_count = int(row.total_reviews) if row and row.total_reviews is not None else 0
        return {
            "average_rating": round(avg_score, 2),
            "total_reviews": total_count
        }
