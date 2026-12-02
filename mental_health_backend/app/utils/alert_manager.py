import time
import os
import json
import logging
import aiohttp
import asyncio
from typing import Optional, Dict
from app.database.redis_client import redis_manager

logger = logging.getLogger("mha-backend")

class AlertManager:
    """
    Production-grade Alert Manager for critical platform anomaly detection.
    Tracks error rates and thresholds using an async Redis sliding-window counter.
    Falls back gracefully to local logging if Redis is unavailable, ensuring
    monitoring never interrupts patient consultations or wallet transactions.
    """
    def __init__(self):
        self.webhook_url = os.getenv("SLACK_WEBHOOK_URL", "") 
        self.window_seconds = 60
        self.cooldown_seconds = 300  # 5-minute cooldown per event type
        self.thresholds: Dict[str, int] = {
            "500_errors": 10,
            "payment_failures": 5,
            "login_failures": 20,
            "redis_disconnect": 1,
            "mongo_disconnect": 1
        }
    
    async def record_event(self, event_type: str):
        """
        Record an anomalous event (e.g. 500 error, payment failure) in a sliding window.
        Triggers an alert webhook if the event frequency exceeds the configured threshold.
        """
        try:
            # Fallback if Redis is down
            if not await redis_manager.is_healthy():
                logger.critical(f"PRODUCTION ALERT: {event_type} event recorded (Redis unavailable).")
                await self.send_webhook(f"🚨 PRODUCTION ALERT: `{event_type}` event recorded (Redis unavailable).")
                return

            redis = await redis_manager.get_client()
            if not redis:
                logger.critical(f"PRODUCTION ALERT: Could not obtain Redis client for alert: {event_type}")
                return

            key = f"alerts:events:{event_type}"
            now = time.time()
            unique_member = f"{now}:{os.urandom(4).hex()}"
            
            # 1. Add event to sorted set (score = timestamp)
            await redis.zadd(key, {unique_member: now})
            
            # 2. Remove events older than sliding window
            await redis.zremrangebyscore(key, "-inf", now - self.window_seconds)
            
            # 3. Set TTL on the key to prevent unbounded growth if events stop
            await redis.expire(key, self.window_seconds * 2)

            # 4. Count recent events in window
            count = await redis.zcard(key)
            
            threshold = self.thresholds.get(event_type, 10)
            if count >= threshold:
                # 5. Check cooldown to prevent duplicate alert spamming
                cooldown_key = f"alerts:cooldown:{event_type}"
                is_in_cooldown = await redis.exists(cooldown_key)
                
                if not is_in_cooldown:
                    # Set atomic cooldown
                    await redis.setex(cooldown_key, self.cooldown_seconds, "1")
                    logger.critical(
                        f"🚨 PRODUCTION ALERT: {event_type} threshold breached! "
                        f"({count} events in {self.window_seconds}s, threshold={threshold})"
                    )
                    await self.send_webhook(
                        f"🚨 *PRODUCTION ALERT*: `{event_type}` threshold breached!\n"
                        f"• Rate: *{count}* events in the last {self.window_seconds} seconds\n"
                        f"• Threshold: *{threshold}*\n"
                        f"• Cooldown: *{self.cooldown_seconds // 60}* minutes"
                    )
        except Exception as e:
            # Monitoring failure must NEVER crash business logic
            logger.error(f"AlertManager failed to record event '{event_type}': {e}", exc_info=True)

    async def send_webhook(self, message: str):
        """Dispatch JSON alert to configured Slack/Discord/custom webhook."""
        if not self.webhook_url:
            return
        try:
            timeout = aiohttp.ClientTimeout(total=5.0)
            async with aiohttp.ClientSession(timeout=timeout) as session:
                async with session.post(self.webhook_url, json={"text": message}) as resp:
                    if resp.status >= 400:
                        logger.warning(f"Alert webhook returned non-success HTTP status: {resp.status}")
        except Exception as e:
            logger.error(f"Alert webhook dispatch failed: {e}")

alert_manager = AlertManager()
