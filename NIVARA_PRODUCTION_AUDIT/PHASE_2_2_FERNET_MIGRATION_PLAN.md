# NIVARA — FERNET SECRET ROTATION & ENCRYPTION MIGRATION PLAN
**Document Version:** 1.0.0  
**Phase:** 2.2 — Cryptographic Security Hardening  
**Target Services:** `mental_health_backend` / MongoDB Atlas  
**Classification:** HIGH INTEGRITY — DATABASE & CRYPTO INFRASTRUCTURE  

---

## 1. EXECUTIVE SUMMARY & WARNING

In the NIVARA backend, symmetric field-level encryption is powered by the `cryptography.fernet.Fernet` module using the `FERNET_SECRET` environment variable.

### ⚠️ CRITICAL OPERATIONAL WARNING
Fernet is an authenticated symmetric cipher (AES-128-CBC + HMAC-SHA256 with timestamp verification). **It cannot decrypt ciphertext created under a different key.**

If a DevOps administrator naively updates `FERNET_SECRET` in the Render dashboard without executing a dual-key migration:
1. Every active session in MongoDB will contain a `refreshToken` encrypted with the old key.
2. Subsequent calls to `/api/v1/auth/refresh` or session validation will raise `cryptography.fernet.InvalidToken`.
3. All existing users, doctors, counselors, and admins will experience sudden, unrecoverable session failures upon access token expiry.

This document specifies the zero-downtime, dual-key migration architecture using cryptography's `MultiFernet` standard.

---

## 2. INVENTORY OF FERNET-ENCRYPTED DATA

Comprehensive code audit of `mental_health_backend/` identifies the following single collection and field utilizing Fernet encryption:

| Collection Name | Encrypted Field | Usage Site | Description |
|---|---|---|---|
| `sessions_collection` (or `sessions`) | `refreshToken` | `app/services/auth_service.py`<br>`app/services/session_service.py` | Encrypted JWT refresh token stored at rest for session tracking and revocation verification. |

*(Note: Other sensitive tokens like executive JWE tokens use RFC 7518 JWE `A256CBC-HS512` with `JWE_SECRET_KEY`, and patient notes/health records use field-level hashing and access control rules).*

---

## 3. DUAL-KEY MULTIFERNET ARCHITECTURE

Python's `cryptography.fernet.MultiFernet` accepts a list of Fernet instances:
```python
from cryptography.fernet import Fernet, MultiFernet

f_primary = Fernet(new_key)
f_secondary = Fernet(old_key)
mf = MultiFernet([f_primary, f_secondary])
```

### MultiFernet Properties:
1. **Encryption**: `mf.encrypt(data)` always encrypts with the **primary** (first) key (`new_key`).
2. **Decryption**: `mf.decrypt(ciphertext)` tries each key in order. If ciphertext was encrypted with `old_key`, it decrypts successfully using the fallback key.
3. **Re-encryption (Rotation)**: `mf.rotate(ciphertext)` decrypts using whatever key matches, and immediately re-encrypts using the primary `new_key`, preserving ciphertext freshness.

---

## 4. ZERO-DOWNTIME MIGRATION PHASES

The migration consists of three controlled operational phases:

```
[Phase A: Dual-Key Read/Write] 
  - Render env has FERNET_KEYS="new_key,old_key"
  - App can read both old and new tokens
  - All new sessions written with new_key

[Phase B: Offline/Online Batch Re-encryption]
  - Run migrate_fernet_tokens.py
  - Scans all active sessions
  - Re-encrypts old ciphertext to new ciphertext in MongoDB

[Phase C: Old Key Retirement]
  - Remove old_key from FERNET_KEYS
  - Render env has only FERNET_SECRET="new_key"
  - Migration complete
```

---

## 5. RE-ENCRYPTION SCRIPT SPECIFICATION

A standalone, idempotent migration script is provided for execution against MongoDB.

### File Location: `scripts/migrate_fernet_tokens.py`

```python
"""
NIVARA — Fernet Re-encryption Migration Tool
Safely rotates encrypted refresh tokens from OLD_KEY to NEW_KEY.
"""
import os
import sys
import asyncio
from motor.motor_asyncio import AsyncIOMotorClient
from cryptography.fernet import Fernet, MultiFernet, InvalidToken

async def run_migration(mongo_uri: str, db_name: str, old_key: str, new_key: str, batch_size: int = 100):
    print("=" * 65)
    print("NIVARA — FERNET DATABASE RE-ENCRYPTION TOOL")
    print("=" * 65)
    
    f_new = Fernet(new_key.encode() if isinstance(new_key, str) else new_key)
    f_old = Fernet(old_key.encode() if isinstance(old_key, str) else old_key)
    mf = MultiFernet([f_new, f_old])
    
    client = AsyncIOMotorClient(mongo_uri)
    db = client[db_name]
    sessions_coll = db["sessions"]
    
    # Query all active sessions with a refreshToken
    query = {"refreshToken": {"$exists": True, "$ne": None}}
    total_count = await sessions_coll.count_documents(query)
    print(f"[*] Found {total_count} candidate session documents to evaluate.")
    
    migrated_count = 0
    already_migrated_count = 0
    error_count = 0
    
    cursor = sessions_coll.find(query).batch_size(batch_size)
    
    async for doc in cursor:
        doc_id = doc["_id"]
        raw_ciphertext = doc["refreshToken"]
        
        if not isinstance(raw_ciphertext, str):
            continue
            
        token_bytes = raw_ciphertext.encode("utf-8")
        
        # Test if already decryptable solely by f_new
        try:
            f_new.decrypt(token_bytes)
            # Already encrypted with new key -> idempotent pass
            already_migrated_count += 1
            continue
        except InvalidToken:
            pass # Requires rotation
            
        # Rotate ciphertext from old to new
        try:
            rotated_ciphertext = mf.rotate(token_bytes).decode("utf-8")
            
            await sessions_coll.update_one(
                {"_id": doc_id},
                {"$set": {
                    "refreshToken": rotated_ciphertext,
                    "fernetKeyVersion": 2,
                    "reencryptedAt": asyncio.get_event_loop().time()
                }}
            )
            migrated_count += 1
            if migrated_count % 50 == 0:
                print(f" -> Migrated {migrated_count}/{total_count} documents...")
        except InvalidToken:
            print(f"[!] Warning: Document {doc_id} could not be decrypted by either key. Flagging inactive.")
            await sessions_coll.update_one(
                {"_id": doc_id},
                {"$set": {"isActive": False, "migrationError": "InvalidToken"}}
            )
            error_count += 1
            
    print("=" * 65)
    print("MIGRATION COMPLETED SUCCESSFULLY")
    print(f"Total Evaluated:    {total_count}")
    print(f"Already New Key:    {already_migrated_count}")
    print(f"Successfully Rotated:{migrated_count}")
    print(f"Failed / Inactivated:{error_count}")
    print("=" * 65)

if __name__ == "__main__":
    old_k = os.getenv("OLD_FERNET_SECRET")
    new_k = os.getenv("NEW_FERNET_SECRET")
    uri = os.getenv("MONGODB_URL", "mongodb://localhost:27017")
    database = os.getenv("DATABASE_NAME", "mental_health_db")
    
    if not old_k or not new_k:
        print("ERROR: OLD_FERNET_SECRET and NEW_FERNET_SECRET must be set.")
        sys.exit(1)
        
    asyncio.run(run_migration(uri, database, old_k, new_k))
```

---

## 6. VERIFICATION & SAFETY CONTROLS

### 1. Idempotency Guarantee
The script tests `f_new.decrypt(token_bytes)` first. If the token is already encrypted with `new_key`, it is skipped. The script can be run multiple times safely without double-encrypting or corrupting records.

### 2. Failure Recovery & Error Flagging
If any corrupted or obsolete session cannot be decrypted by either key, it is NOT left in a half-broken state. The script explicitly marks `isActive: False` and adds `migrationError: "InvalidToken"`, allowing the user to cleanly re-authenticate without crash loops.

### 3. Alternative Rapid Pilot Strategy (Session Flush)
If rotating keys during a pre-pilot maintenance window where zero users are in live consultations:
1. Mark all existing sessions inactive in MongoDB:
   ```javascript
   db.sessions.updateMany({}, { $set: { isActive: false, revokedReason: "key_rotation" } });
   ```
2. Update `FERNET_SECRET` in Render environment variables.
3. Users simply re-login once on their mobile or web client. This is 100% clean and eliminates the need for any database data modification.
