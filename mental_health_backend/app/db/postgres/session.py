"""
app/db/postgres/session.py — PostgreSQL Asynchronous Connection Engine & Session Factory
========================================================================================
Manages SQLAlchemy 2.x asynchronous database engine, connection pooling, session lifecycle,
FastAPI dependency injection, and health verification.
"""

import os
import logging
from typing import AsyncGenerator, Optional
from urllib.parse import urlparse

from sqlalchemy.ext.asyncio import (
    create_async_engine,
    AsyncSession,
    async_sessionmaker,
    AsyncEngine
)
from sqlalchemy import text

logger = logging.getLogger("mha-backend")

def get_database_url() -> str:
    """
    Constructs or normalizes the authoritative PostgreSQL database connection URL.
    Supports DATABASE_URL or individual POSTGRES_* environment variables.
    """
    url = os.getenv("DATABASE_URL", "").strip()
    
    if url:
        # Normalize protocol for asyncpg if standard postgresql:// or postgres:// is passed
        if url.startswith("postgres://"):
            url = url.replace("postgres://", "postgresql+asyncpg://", 1)
        elif url.startswith("postgresql://"):
            url = url.replace("postgresql://", "postgresql+asyncpg://", 1)
        return url

    # Fallback to discrete parameters
    host = os.getenv("POSTGRES_HOST", "localhost")
    port = os.getenv("POSTGRES_PORT", "5432")
    db_name = os.getenv("POSTGRES_DB", "mha_postgres")
    user = os.getenv("POSTGRES_USER", "postgres")
    password = os.getenv("POSTGRES_PASSWORD", "")
    sslmode = os.getenv("POSTGRES_SSLMODE")

    auth = f"{user}:{password}@" if password else f"{user}@"
    base_url = f"postgresql+asyncpg://{auth}{host}:{port}/{db_name}"
    
    if sslmode:
        base_url += f"?ssl={sslmode}"
        
    return base_url

DATABASE_URL = get_database_url()

# Configure engine parameters
engine_kwargs = {
    "echo": os.getenv("POSTGRES_ECHO", "false").lower() in ("true", "1"),
    "future": True,
}

if "sqlite" in DATABASE_URL:
    # In-memory or file-based SQLite test engine
    engine_kwargs["connect_args"] = {"check_same_thread": False}
else:
    # PostgreSQL async connection pool
    engine_kwargs.update({
        "pool_size": int(os.getenv("POSTGRES_POOL_SIZE", "10")),
        "max_overflow": int(os.getenv("POSTGRES_MAX_OVERFLOW", "20")),
        "pool_pre_ping": True,
        "pool_recycle": int(os.getenv("POSTGRES_POOL_RECYCLE", "300")),
    })

# Global engine instance
async_engine: AsyncEngine = create_async_engine(DATABASE_URL, **engine_kwargs)

# Global session maker
AsyncSessionLocal = async_sessionmaker(
    bind=async_engine,
    class_=AsyncSession,
    expire_on_commit=False,
    autoflush=False,
)

async def get_db() -> AsyncGenerator[AsyncSession, None]:
    """
    FastAPI dependency that provides an isolated async database session per request.
    Automatically rolls back on uncaught exceptions and closes the session.
    """
    async with AsyncSessionLocal() as session:
        try:
            yield session
        except Exception as exc:
            await session.rollback()
            raise exc
        finally:
            await session.close()

async def is_postgres_healthy() -> bool:
    """
    Executes a fast probe (`SELECT 1`) to verify active database connectivity.
    Returns True if healthy; returns False if unreachable or during transient network blips.
    """
    try:
        async with AsyncSessionLocal() as session:
            await session.execute(text("SELECT 1"))
            return True
    except Exception as e:
        logger.debug(f"PostgreSQL health probe failed: {e}")
        return False

async def close_postgres_engine():
    """Properly disposes of all pooled database connections during application shutdown."""
    if async_engine:
        await async_engine.dispose()
        logger.info("🔒 PostgreSQL connection engine disposed cleanly.")
