from fastapi import APIRouter, Query
from typing import Dict, Any, List
from app.database.mongo import db

router = APIRouter(prefix="/api/search", tags=["Global Search Engine"])

@router.get("/")
async def global_search(query: str = Query(..., min_length=2)):
    """
    Global Search across Experts, Courses, Communities utilizing MongoDB Atlas Search.
    
    NOTE: Requires an Atlas Search Index named 'default' on the targeted collections.
    """
    results = {
        "experts": [],
        "courses": [],
        "communities": []
    }
    
    # 1. Search Experts (Counselors, Psychiatrists, etc)
    # If Atlas Search is not enabled, this uses regex fallback. 
    # In Production, this should strictly be $search.
    try:
        # Atlas $search pipeline
        search_pipeline = [
            {
                "$search": {
                    "index": "default",
                    "text": {
                        "query": query,
                        "path": ["firstName", "lastName", "specialization", "skills", "languages"]
                    }
                }
            },
            {"$limit": 5}
        ]
        
        # Searching counselors as an example
        c_cursor = db["counselors"].aggregate(search_pipeline)
        results["experts"] = [doc async for doc in c_cursor]
        
    except Exception as e:
        # Fallback to regex if Atlas Search is not configured on this environment
        fallback_query = {
            "$or": [
                {"firstName": {"$regex": query, "$options": "i"}},
                {"lastName": {"$regex": query, "$options": "i"}},
                {"specialization": {"$regex": query, "$options": "i"}}
            ]
        }
        c_cursor = db["counselors"].find(fallback_query).limit(5)
        results["experts"] = [doc async for doc in c_cursor]

    # 2. Search Courses
    try:
        c_cursor = db["courses"].find({"title": {"$regex": query, "$options": "i"}, "published": True}).limit(5)
        results["courses"] = [doc async for doc in c_cursor]
    except Exception:
        pass

    # 3. Search Communities
    try:
        com_cursor = db["communities"].find({
            "$or": [
                {"name": {"$regex": query, "$options": "i"}},
                {"tags": {"$regex": query, "$options": "i"}}
            ]
        }).limit(5)
        results["communities"] = [doc async for doc in com_cursor]
    except Exception:
        pass
        
    # Clean ObjectIds for JSON serialization
    for key in results:
        for item in results[key]:
            if "_id" in item:
                item["_id"] = str(item["_id"])

    return {
        "success": True,
        "query": query,
        "results": results
    }
