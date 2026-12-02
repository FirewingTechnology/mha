import os
import redis.asyncio as redis
from dotenv import load_dotenv

load_dotenv()

REDIS_URL = os.getenv("REDIS_URL", "redis://localhost:6379/0")
# Socket.IO adapter uses DB 1 to avoid conflicts with locks/cache on DB 0
REDIS_SOCKETIO_URL = os.getenv("REDIS_SOCKETIO_URL", "redis://localhost:6379/1")


class RedisClient:
    def __init__(self):
        self.redis = None
        self._socketio_pool = None

    async def connect(self):
        if not self.redis:
            self.redis = redis.from_url(
                REDIS_URL,
                decode_responses=True,
                socket_connect_timeout=5,
                retry_on_timeout=True,
            )

    async def get_client(self):
        await self.connect()
        return self.redis

    async def is_healthy(self):
        try:
            await self.connect()
            return await self.redis.ping()
        except Exception:
            return False

    @staticmethod
    def get_socketio_url() -> str:
        """Return the Redis URL for the Socket.IO AsyncRedisManager.
        Uses a separate DB index so pub/sub traffic doesn't pollute
        the main application cache / lock namespace."""
        return REDIS_SOCKETIO_URL


redis_manager = RedisClient()
