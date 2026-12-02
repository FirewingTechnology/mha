import json
from functools import wraps
from fastapi import Request
from app.database.redis_client import redis_manager
import logging

logger = logging.getLogger(__name__)

def analytics_cache(ttl_seconds: int = 300):
    """
    Decorator to cache the JSON response of an API endpoint in Redis.
    Uses the request path and query params as the cache key.
    """
    def decorator(func):
        @wraps(func)
        async def wrapper(*args, **kwargs):
            # Find request object in kwargs
            request: Request = kwargs.get('request')
            if not request:
                for arg in args:
                    if isinstance(arg, Request):
                        request = arg
                        break
            
            if not request:
                # If no request object is found, we bypass caching
                return await func(*args, **kwargs)

            # Generate cache key
            cache_key = f"analytics_cache:{request.url.path}?{request.url.query}"
            
            try:
                redis = await redis_manager.get_client()
                cached_data = await redis.get(cache_key)
                if cached_data:
                    return json.loads(cached_data)
            except Exception as e:
                logger.error(f"Redis cache read error: {e}")

            # Execute the actual function
            response = await func(*args, **kwargs)

            try:
                # Cache the response
                redis = await redis_manager.get_client()
                # Ensure the response is serializable
                if isinstance(response, dict) or isinstance(response, list):
                    await redis.setex(cache_key, ttl_seconds, json.dumps(response, default=str))
            except Exception as e:
                logger.error(f"Redis cache write error: {e}")

            return response
        return wrapper
    return decorator
