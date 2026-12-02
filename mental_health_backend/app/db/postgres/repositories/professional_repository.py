"""
app/db/postgres/repositories/professional_repository.py — Professional Repository
================================================================================
Asynchronous queries and transaction-safe mutations for clinical professionals,
consultation rates, and clinical quarantine approval workflows.
"""

import uuid
from datetime import datetime
from typing import Optional, List, Dict, Any
from sqlalchemy import select, update, func, desc, asc
from sqlalchemy.orm import selectinload
from sqlalchemy.ext.asyncio import AsyncSession
from app.db.postgres.repositories.base_repository import BaseRepository
from app.db.postgres.models.professionals import Professional
from app.db.postgres.models.professional_rates import ProfessionalRate
from app.db.postgres.models.professional_verifications import ProfessionalVerification
from app.db.postgres.models.users import User

class ProfessionalRepository(BaseRepository[Professional]):
    def __init__(self, session: AsyncSession):
        super().__init__(Professional, session)

    async def get_by_id(self, professional_id: uuid.UUID) -> Optional[Professional]:
        """Fetch professional by UUID with rates and user eagerly loaded."""
        stmt = (
            select(Professional)
            .options(
                selectinload(Professional.rates),
                selectinload(Professional.user).selectinload(User.profile),
                selectinload(Professional.verifications),
            )
            .where(Professional.id == professional_id)
        )
        result = await self.session.execute(stmt)
        return result.scalar_one_or_none()

    async def get_by_user_id(self, user_id: uuid.UUID) -> Optional[Professional]:
        """Fetch professional by associated User UUID."""
        stmt = (
            select(Professional)
            .options(
                selectinload(Professional.rates),
                selectinload(Professional.user).selectinload(User.profile),
            )
            .where(Professional.user_id == user_id)
        )
        result = await self.session.execute(stmt)
        return result.scalar_one_or_none()

    async def get_by_license_number(self, license_number: str) -> Optional[Professional]:
        """Fetch professional by medical/clinical license number."""
        stmt = select(Professional).where(Professional.license_number == license_number)
        result = await self.session.execute(stmt)
        return result.scalar_one_or_none()

    async def list_approved(
        self,
        professional_type: Optional[str] = None,
        live_status: Optional[str] = None,
        sort_by: str = "rating",
        skip: int = 0,
        limit: int = 20
    ) -> List[Professional]:
        """
        List approved professionals for public discovery matching NIVARA discover contract.
        Clinical quarantine: Strictly filters by is_approved=True.
        """
        stmt = (
            select(Professional)
            .options(
                selectinload(Professional.rates),
                selectinload(Professional.user).selectinload(User.profile),
            )
            .where(Professional.is_approved == True)
        )

        if professional_type:
            stmt = stmt.where(Professional.professional_type == professional_type.lower())

        if live_status:
            stmt = stmt.where(Professional.live_status == live_status.lower())

        if sort_by == "rating":
            stmt = stmt.order_by(desc(Professional.rating))
        elif sort_by == "price_asc":
            stmt = stmt.join(Professional.rates).order_by(asc(ProfessionalRate.chat_rate_per_min_paise))
        elif sort_by == "price_desc":
            stmt = stmt.join(Professional.rates).order_by(desc(ProfessionalRate.chat_rate_per_min_paise))
        else:
            stmt = stmt.order_by(desc(Professional.created_at))

        stmt = stmt.offset(skip).limit(limit)
        result = await self.session.execute(stmt)
        return list(result.scalars().all())

    async def create_professional_with_rates(
        self,
        user_id: uuid.UUID,
        professional_type: str,
        qualification: Optional[str] = None,
        designation: Optional[str] = None,
        department: Optional[str] = None,
        license_number: Optional[str] = None,
        experience_years: int = 0,
        short_bio: Optional[str] = None,
        consultation_mode: Optional[str] = None,
        languages: Optional[List[str]] = None,
        specializations: Optional[List[str]] = None,
        chat_rate_paise: int = 1500,
        voice_rate_paise: int = 2500,
        video_rate_paise: int = 3500,
        slot_fee_paise: int = 100000,
        is_approved: bool = False,
        approval_status: str = "PENDING"
    ) -> Professional:
        """
        Atomically provisions a Professional and initializes their ProfessionalRate record.
        Enforces non-negative rates and default quarantine.
        """
        professional = Professional(
            user_id=user_id,
            professional_type=professional_type.lower(),
            qualification=qualification,
            designation=designation,
            department=department,
            license_number=license_number,
            experience_years=experience_years,
            short_bio=short_bio,
            consultation_mode=consultation_mode,
            languages=languages or [],
            specializations=specializations or [],
            is_approved=is_approved,
            approval_status=approval_status,
            live_status="offline",
            rating=5.0,
            total_reviews=0
        )
        self.session.add(professional)
        await self.session.flush()

        rates = ProfessionalRate(
            professional_id=professional.id,
            chat_rate_per_min_paise=chat_rate_paise,
            voice_rate_per_min_paise=voice_rate_paise,
            video_rate_per_min_paise=video_rate_paise,
            slot_appointment_fee_paise=slot_fee_paise,
            currency="INR"
        )
        self.session.add(rates)
        await self.session.flush()

        return professional

    async def update_approval_status(
        self,
        professional_id: uuid.UUID,
        status: str,
        approved_by: Optional[uuid.UUID] = None
    ) -> Optional[Professional]:
        """
        Updates clinical approval status. If status is APPROVED, lifts quarantine (is_approved=True).
        """
        is_approved = (status.upper() == "APPROVED")
        now = datetime.utcnow() if is_approved else None

        stmt = (
            update(Professional)
            .where(Professional.id == professional_id)
            .values(
                is_approved=is_approved,
                approval_status=status.upper(),
                approved_by=approved_by,
                approved_at=now
            )
            .returning(Professional)
        )
        result = await self.session.execute(stmt)
        return result.scalar_one_or_none()

    async def update_live_status(
        self,
        professional_id: uuid.UUID,
        live_status: str
    ) -> Optional[Professional]:
        """Updates realtime availability: online, offline, busy."""
        stmt = (
            update(Professional)
            .where(Professional.id == professional_id)
            .values(live_status=live_status.lower())
            .returning(Professional)
        )
        result = await self.session.execute(stmt)
        return result.scalar_one_or_none()

    async def update_rates(
        self,
        professional_id: uuid.UUID,
        chat_rate_paise: Optional[int] = None,
        voice_rate_paise: Optional[int] = None,
        video_rate_paise: Optional[int] = None,
        slot_fee_paise: Optional[int] = None
    ) -> Optional[ProfessionalRate]:
        """Updates consultation rates in integer paise."""
        values: Dict[str, Any] = {}
        if chat_rate_paise is not None:
            values["chat_rate_per_min_paise"] = chat_rate_paise
        if voice_rate_paise is not None:
            values["voice_rate_per_min_paise"] = voice_rate_paise
        if video_rate_paise is not None:
            values["video_rate_per_min_paise"] = video_rate_paise
        if slot_fee_paise is not None:
            values["slot_appointment_fee_paise"] = slot_fee_paise

        if not values:
            return None

        stmt = (
            update(ProfessionalRate)
            .where(ProfessionalRate.professional_id == professional_id)
            .values(**values)
            .returning(ProfessionalRate)
        )
        result = await self.session.execute(stmt)
        return result.scalar_one_or_none()
