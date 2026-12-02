"""
app/db/postgres/repositories/user_repository.py — User & Profile Repository
===========================================================================
Specialized query methods for user authentication, multi-identifier lookup,
and profile management.
"""

from typing import Optional, List
import uuid
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, or_
from sqlalchemy.orm import selectinload

from app.db.postgres.models.users import User, UserRole
from app.db.postgres.models.user_profiles import UserProfile
from app.db.postgres.models.roles import Role
from app.db.postgres.repositories.base_repository import BaseRepository

class UserRepository(BaseRepository[User]):
    def __init__(self, session: AsyncSession):
        super().__init__(User, session)

    async def get_by_identifier(self, identifier: str) -> Optional[User]:
        """
        Resolves a user using any valid identity attribute:
        - Email address
        - Phone number
        - Username
        - Custom business ID (MHA-P..., MHA-D...)
        - Legacy MongoDB ObjectId hex string
        - Direct UUID string
        """
        if not identifier:
            return None

        clean_id = str(identifier).strip()
        conditions = [
            User.email == clean_id,
            User.phone_number == clean_id,
            User.username == clean_id.lower(),
            User.custom_id == clean_id,
            User.legacy_mongo_id == clean_id,
        ]

        try:
            parsed_uuid = uuid.UUID(clean_id)
            conditions.append(User.id == parsed_uuid)
        except (ValueError, AttributeError):
            pass

        stmt = (
            select(User)
            .where(or_(*conditions))
            .options(
                selectinload(User.profile),
                selectinload(User.wallet),
                selectinload(User.user_roles).selectinload(UserRole.role)
            )
        )
        result = await self.session.execute(stmt)
        return result.scalar_one_or_none()

    async def resolve_user_flexible(self, identifier: str) -> Optional[User]:
        """Alias for get_by_identifier."""
        return await self.get_by_identifier(identifier)

    async def get_by_email(self, email: str) -> Optional[User]:
        """Fetch user by email address."""
        return await self.get_by_identifier(email)

    async def get_by_custom_id(self, custom_id: str) -> Optional[User]:
        """Fetch user by custom ID (e.g. MHA-P-10023, MHA-D-40012)."""
        return await self.get_by_identifier(custom_id)

    async def get_by_legacy_mongo_id(self, legacy_id: str) -> Optional[User]:
        """Fetch user by legacy MongoDB ObjectId hex string."""
        return await self.get_by_identifier(legacy_id)

    async def create_user_with_profile(
        self,
        *,
        email: Optional[str] = None,
        phone_number: Optional[str] = None,
        username: Optional[str] = None,
        password_hash: Optional[str] = None,
        custom_id: Optional[str] = None,
        legacy_mongo_id: Optional[str] = None,
        first_name: Optional[str] = None,
        last_name: Optional[str] = None,
        gender: Optional[str] = None,
        role_name: str = "patient"
    ) -> User:
        """Atomic factory creating User, UserProfile, and assigning default Role."""
        new_user = User(
            email=email.strip().lower() if email else None,
            phone_number=phone_number.strip() if phone_number else None,
            username=username.strip().lower() if username else None,
            password_hash=password_hash,
            custom_id=custom_id,
            legacy_mongo_id=legacy_mongo_id,
            is_active=True,
            is_verified=False
        )
        self.session.add(new_user)
        await self.session.flush()

        # Create Profile
        profile = UserProfile(
            user_id=new_user.id,
            first_name=first_name,
            last_name=last_name,
            gender=gender
        )
        self.session.add(profile)

        # Lookup or create role
        role_stmt = select(Role).where(Role.name == role_name)
        role_res = await self.session.execute(role_stmt)
        role_obj = role_res.scalar_one_or_none()
        if not role_obj:
            role_obj = Role(name=role_name, display_name=role_name.capitalize())
            self.session.add(role_obj)
            await self.session.flush()

        user_role = UserRole(user_id=new_user.id, role_id=role_obj.id)
        self.session.add(user_role)
        await self.session.flush()

        return new_user
