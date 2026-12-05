"""
app/db/mongo_outbox/outbox_manager.py — MongoDB Durable Outbox Publisher
========================================================================
Persists business events directly to MongoDB collection `mongo_outbox_events`
within the same MongoDB database session/transaction where supported, closing
the crash-divergence failure window in MongoDB-primary operation.
"""

import uuid
import logging
from enum import Enum
from datetime import datetime, timedelta, timezone, timedelta
from typing import Optional, Dict, Any, List

logger = logging.getLogger("nivara.mongo_outbox.manager")


class MongoOutboxStatus(str, Enum):
    PENDING = "PENDING"
    PROCESSING = "PROCESSING"
    PROCESSED = "PROCESSED"
    FAILED = "FAILED"
    DEAD_LETTER = "DEAD_LETTER"


MongoOutboxEvent = Dict[str, Any]


class MongoOutboxManager:
    """Publishes and tracks durable outbox events within MongoDB-primary datastore."""

    COLLECTION_NAME = "mongo_outbox_events"

    def __init__(self, mongo_db: Optional[Any] = None):
        self._mongo_db = mongo_db

    def _get_db(self) -> Any:
        if self._mongo_db is not None:
            return self._mongo_db
        try:
            from app.database.mongo import db
            return db
        except Exception:
            return None

    def _get_collection(self) -> Any:
        db = self._get_db()
        if db is None:
            return None
        if hasattr(db, "__getitem__"):
            return db[self.COLLECTION_NAME]
        return None

    async def enqueue_event(
        self,
        event_type: str,
        aggregate_type: str,
        aggregate_id: str,
        payload: Dict[str, Any],
        idempotency_key: Optional[str] = None,
        correlation_id: Optional[str] = None,
        session: Optional[Any] = None,
    ) -> Optional[str]:
        """
        Durably persists an outbox event to MongoDB `mongo_outbox_events`.
        If a `session` is provided (e.g., inside an active MongoDB multi-document transaction),
        the event is committed atomically with the business mutation.
        """
        col = self._get_collection()
        if col is None:
            logger.warning("[MongoOutbox] MongoDB database unavailable; cannot enqueue outbox event.")
            return None

        event_id = str(uuid.uuid4())
        now = datetime.now(timezone.utc)

        # Enforce clinical data minimization: strip sensitive clinical narratives
        sanitized_payload = dict(payload)
        for sensitive_key in ("notes", "clinical_summary", "prescription_text", "password_hash", "reasonForVisit", "reason"):
            if sensitive_key in sanitized_payload:
                sanitized_payload[sensitive_key] = "[REDACTED_CLINICAL_DATA]"

        doc = {
            "event_id": event_id,
            "event_type": event_type,
            "aggregate_type": aggregate_type,
            "aggregate_id": str(aggregate_id),
            "payload": sanitized_payload,
            "schema_version": 1,
            "status": "PENDING",
            "attempt_count": 0,
            "next_retry_at": None,
            "last_error": None,
            "idempotency_key": idempotency_key or event_id,
            "correlation_id": correlation_id,
            "created_at": now,
            "processed_at": None,
        }

        try:
            if session is not None and hasattr(col, "insert_one"):
                # Write inside the active MongoDB transaction
                await col.insert_one(doc, session=session)
            elif hasattr(col, "insert_one"):
                # Standalone durable write
                await col.insert_one(doc)
            elif isinstance(col, list):
                # In-memory test mock list
                col.append(doc)

            logger.info(f"[MongoOutbox] Durably enqueued event {event_id} ({event_type}) for aggregate {aggregate_id}")
            return event_id
        except Exception as exc:
            logger.error(f"[MongoOutbox] Failed to enqueue outbox event: {exc}")
            raise

    async def fetch_pending_events(self, batch_size: int = 50) -> List[Dict[str, Any]]:
        """Fetches pending or retry-ready events from MongoDB."""
        col = self._get_collection()
        if col is None:
            return []

        now = datetime.now(timezone.utc)
        stale_cutoff = now - timedelta(minutes=5)
        query = {
            "$or": [
                {"status": "PENDING"},
                {
                    "status": "FAILED",
                    "next_retry_at": {"$lte": now}
                },
                {
                    "status": "PROCESSING",
                    "claimed_at": {"$lte": stale_cutoff}
                }
            ]
        }

        if hasattr(col, "find"):
            cursor = col.find(query).sort("created_at", 1).limit(batch_size)
            if hasattr(cursor, "to_list"):
                return await cursor.to_list(length=batch_size)
            return list(cursor)
        elif isinstance(col, list):
            # In-memory mock
            results = []
            for item in col:
                status = item.get("status")
                retry_at = item.get("next_retry_at")
                claimed_at = item.get("claimed_at")
                if (
                    status == "PENDING"
                    or (status == "FAILED" and retry_at and retry_at <= now)
                    or (status == "PROCESSING" and claimed_at and claimed_at <= stale_cutoff)
                ):
                    results.append(item)
                    if len(results) >= batch_size:
                        break
            return results
        return []

    async def claim_event(self, event_id: str) -> bool:
        """Atomically claims an event for processing by setting status to PROCESSING (including stale crash recovery)."""
        col = self._get_collection()
        if col is None:
            return False

        now = datetime.now(timezone.utc)
        stale_cutoff = now - timedelta(minutes=5)
        filter_query = {
            "event_id": event_id,
            "$or": [
                {"status": {"$in": ["PENDING", "FAILED"]}},
                {"status": "PROCESSING", "claimed_at": {"$lte": stale_cutoff}},
            ],
        }
        update_doc = {
            "$set": {
                "status": "PROCESSING",
                "claimed_at": now
            }
        }

        if hasattr(col, "update_one"):
            res = await col.update_one(filter_query, update_doc)
            return getattr(res, "modified_count", 0) > 0
        elif isinstance(col, list):
            for item in col:
                if item.get("event_id") == event_id:
                    status = item.get("status")
                    claimed_at = item.get("claimed_at")
                    if status in ("PENDING", "FAILED") or (
                        status == "PROCESSING" and claimed_at and claimed_at <= stale_cutoff
                    ):
                        item["status"] = "PROCESSING"
                        item["claimed_at"] = now
                        return True
        return False

    async def mark_processed(self, event_id: str) -> bool:
        """Marks event as successfully synchronized to destination datastore."""
        col = self._get_collection()
        if col is None:
            return False

        now = datetime.now(timezone.utc)
        if hasattr(col, "update_one"):
            res = await col.update_one(
                {"event_id": event_id},
                {
                    "$set": {
                        "status": "PROCESSED",
                        "processed_at": now
                    }
                }
            )
            return getattr(res, "modified_count", 0) > 0
        elif isinstance(col, list):
            for item in col:
                if item.get("event_id") == event_id:
                    item["status"] = "PROCESSED"
                    item["processed_at"] = now
                    return True
        return False

    async def mark_failed(
        self,
        event_id: str,
        error_message: str,
        max_retries: int = 5
    ) -> bool:
        """Increments attempt count and applies bounded exponential backoff or DEAD_LETTER state."""
        col = self._get_collection()
        if col is None:
            return False

        # Find current doc
        doc = None
        if hasattr(col, "find_one"):
            doc = await col.find_one({"event_id": event_id})
        elif isinstance(col, list):
            for item in col:
                if item.get("event_id") == event_id:
                    doc = item
                    break

        if not doc:
            return False

        attempts = doc.get("attempt_count", 0) + 1
        now = datetime.now(timezone.utc)

        if attempts >= max_retries:
            status = "DEAD_LETTER"
            next_retry = None
            logger.error(
                f"[MongoOutbox] Event {event_id} ({doc.get('event_type')}) exceeded max retries ({max_retries}). "
                f"Moved to DEAD_LETTER. Last error: {error_message}"
            )
        else:
            status = "FAILED"
            backoff_secs = min(300, 2 ** attempts)
            next_retry = now + timedelta(seconds=backoff_secs)
            logger.warning(
                f"[MongoOutbox] Event {event_id} attempt {attempts} failed. Retry in {backoff_secs}s. Error: {error_message}"
            )

        update_fields = {
            "status": status,
            "attempt_count": attempts,
            "last_error": str(error_message)[:2000],
            "next_retry_at": next_retry
        }

        if hasattr(col, "update_one"):
            await col.update_one({"event_id": event_id}, {"$set": update_fields})
            return True
        elif isinstance(col, list):
            doc.update(update_fields)
            return True
        return False

    async def replay_dead_letter(self, event_id: str) -> bool:
        """Administrative method to re-queue a dead-letter event for synchronization."""
        col = self._get_collection()
        if col is None:
            return False

        update_fields = {
            "status": "PENDING",
            "attempt_count": 0,
            "next_retry_at": None,
            "replayed_at": datetime.now(timezone.utc)
        }
        if hasattr(col, "update_one"):
            res = await col.update_one({"event_id": event_id}, {"$set": update_fields})
            return getattr(res, "modified_count", 0) > 0
        elif isinstance(col, list):
            for item in col:
                if item.get("event_id") == event_id:
                    item.update(update_fields)
                    return True
        return False

    async def replay_dead_letter_events(self, limit: int = 100) -> int:
        """Finds dead letter events and resets them to PENDING."""
        col = self._get_collection()
        if col is None:
            return 0

        replayed_count = 0
        if hasattr(col, "find"):
            cursor = col.find({"status": "DEAD_LETTER"}).limit(limit)
            docs = await cursor.to_list(length=limit) if hasattr(cursor, "to_list") else list(cursor)
            for doc in docs:
                eid = doc.get("event_id")
                if eid and await self.replay_dead_letter(eid):
                    replayed_count += 1
        elif isinstance(col, list):
            for item in col:
                if item.get("status") == "DEAD_LETTER":
                    eid = item.get("event_id")
                    if eid and await self.replay_dead_letter(eid):
                        replayed_count += 1
                        if replayed_count >= limit:
                            break
        return replayed_count


mongo_outbox_manager = MongoOutboxManager()
