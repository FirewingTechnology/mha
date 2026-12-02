import pytest
import asyncio
from unittest.mock import AsyncMock, patch, MagicMock
from app.utils.alert_manager import AlertManager

@pytest.mark.asyncio
async def test_alert_manager_awaits_all_redis_calls():
    alert_mgr = AlertManager()
    alert_mgr.thresholds["test_event"] = 5

    mock_redis = AsyncMock()
    mock_redis.zadd = AsyncMock(return_value=1)
    mock_redis.zremrangebyscore = AsyncMock(return_value=0)
    mock_redis.expire = AsyncMock(return_value=True)
    mock_redis.zcard = AsyncMock(return_value=2)
    mock_redis.exists = AsyncMock(return_value=0)
    mock_redis.setex = AsyncMock(return_value=True)

    with patch("app.utils.alert_manager.redis_manager.is_healthy", AsyncMock(return_value=True)), \
         patch("app.utils.alert_manager.redis_manager.get_client", AsyncMock(return_value=mock_redis)), \
         patch.object(alert_mgr, "send_webhook", AsyncMock()) as mock_webhook:

        await alert_mgr.record_event("test_event")

        # Verify all Redis coroutines were awaited
        mock_redis.zadd.assert_awaited_once()
        mock_redis.zremrangebyscore.assert_awaited_once()
        mock_redis.expire.assert_awaited_once()
        mock_redis.zcard.assert_awaited_once()
        # Count was 2, threshold is 5, so no cooldown check yet
        assert mock_redis.exists.await_count == 0
        assert mock_webhook.await_count == 0

@pytest.mark.asyncio
async def test_alert_threshold_triggers_alert_and_sets_cooldown():
    alert_mgr = AlertManager()
    alert_mgr.thresholds["payment_failures"] = 5

    mock_redis = AsyncMock()
    mock_redis.zadd = AsyncMock(return_value=1)
    mock_redis.zremrangebyscore = AsyncMock(return_value=0)
    mock_redis.expire = AsyncMock(return_value=True)
    mock_redis.zcard = AsyncMock(return_value=5)  # Hit threshold of 5!
    mock_redis.exists = AsyncMock(return_value=0) # Not in cooldown
    mock_redis.setex = AsyncMock(return_value=True)

    with patch("app.utils.alert_manager.redis_manager.is_healthy", AsyncMock(return_value=True)), \
         patch("app.utils.alert_manager.redis_manager.get_client", AsyncMock(return_value=mock_redis)), \
         patch.object(alert_mgr, "send_webhook", AsyncMock()) as mock_webhook:

        await alert_mgr.record_event("payment_failures")

        mock_redis.exists.assert_awaited_once_with("alerts:cooldown:payment_failures")
        mock_redis.setex.assert_awaited_once_with("alerts:cooldown:payment_failures", 300, "1")
        mock_webhook.assert_awaited_once()
        assert "payment_failures" in mock_webhook.call_args[0][0]

@pytest.mark.asyncio
async def test_alert_cooldown_prevents_duplicate_spam():
    alert_mgr = AlertManager()
    alert_mgr.thresholds["payment_failures"] = 5

    mock_redis = AsyncMock()
    mock_redis.zadd = AsyncMock(return_value=1)
    mock_redis.zremrangebyscore = AsyncMock(return_value=0)
    mock_redis.expire = AsyncMock(return_value=True)
    mock_redis.zcard = AsyncMock(return_value=10) # Over threshold!
    mock_redis.exists = AsyncMock(return_value=1)  # ALREADY IN COOLDOWN

    with patch("app.utils.alert_manager.redis_manager.is_healthy", AsyncMock(return_value=True)), \
         patch("app.utils.alert_manager.redis_manager.get_client", AsyncMock(return_value=mock_redis)), \
         patch.object(alert_mgr, "send_webhook", AsyncMock()) as mock_webhook:

        await alert_mgr.record_event("payment_failures")

        mock_redis.exists.assert_awaited_once()
        # setex and send_webhook must NOT be called again during cooldown
        assert mock_redis.setex.await_count == 0
        assert mock_webhook.await_count == 0

@pytest.mark.asyncio
async def test_redis_failure_fallback_logs_and_does_not_crash():
    alert_mgr = AlertManager()

    # Redis is down
    with patch("app.utils.alert_manager.redis_manager.is_healthy", AsyncMock(return_value=False)), \
         patch.object(alert_mgr, "send_webhook", AsyncMock()) as mock_webhook, \
         patch("app.utils.alert_manager.logger.critical") as mock_log:

        # Should not raise exception
        await alert_mgr.record_event("500_errors")

        mock_log.assert_called_once()
        mock_webhook.assert_awaited_once()
        assert "500_errors" in mock_webhook.call_args[0][0]

@pytest.mark.asyncio
async def test_webhook_failure_is_caught_and_does_not_raise():
    alert_mgr = AlertManager()
    alert_mgr.webhook_url = "https://invalid-webhook-url.example/alert"

    with patch("aiohttp.ClientSession.post", side_effect=Exception("Network error")), \
         patch("app.utils.alert_manager.logger.error") as mock_log:

        # Should handle exception gracefully
        await alert_mgr.send_webhook("Test alert message")
        mock_log.assert_called_once()
        assert "failed" in mock_log.call_args[0][0]

@pytest.mark.asyncio
async def test_concurrent_alert_events():
    alert_mgr = AlertManager()
    alert_mgr.thresholds["concurrency_test"] = 100

    mock_redis = AsyncMock()
    mock_redis.zadd = AsyncMock(return_value=1)
    mock_redis.zremrangebyscore = AsyncMock(return_value=0)
    mock_redis.expire = AsyncMock(return_value=True)
    mock_redis.zcard = AsyncMock(return_value=1)
    mock_redis.exists = AsyncMock(return_value=0)

    with patch("app.utils.alert_manager.redis_manager.is_healthy", AsyncMock(return_value=True)), \
         patch("app.utils.alert_manager.redis_manager.get_client", AsyncMock(return_value=mock_redis)), \
         patch.object(alert_mgr, "send_webhook", AsyncMock()):

        # Send 20 concurrent events
        tasks = [alert_mgr.record_event("concurrency_test") for _ in range(20)]
        await asyncio.gather(*tasks)

        assert mock_redis.zadd.await_count == 20
        assert mock_redis.zcard.await_count == 20
