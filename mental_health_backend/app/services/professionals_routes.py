from fastapi import APIRouter, HTTPException, Query
from typing import List, Optional
from app.database.mongo import (
    psychiatrist_collection,
    mentor_collection,
    business_coach_collection,
    buddy_collection,
    counselor_collection,
)
from bson import ObjectId
from datetime import datetime

router = APIRouter(prefix="/api/professionals", tags=["professionals"])

# ====== DISCOVER PROFESSIONALS (NIVARA V2) ======
@router.get("/discover")
async def discover_professionals(
    role: Optional[str] = Query(None, description="Filter by role"),
    live_status: Optional[str] = Query(None, description="Filter by liveStatus (online, busy, offline)"),
    sort_by: Optional[str] = Query("rating", description="rating, price_asc, price_desc"),
    skip: int = Query(0),
    limit: int = Query(20),
):
    try:
        skip_val = int(skip.default if hasattr(skip, 'default') else (skip or 0))
    except Exception:
        skip_val = 0
        
    try:
        limit_val = int(limit.default if hasattr(limit, 'default') else (limit or 20))
    except Exception:
        limit_val = 20

    role_val = str(role) if role and not hasattr(role, 'default') else (role.default if hasattr(role, 'default') and role.default is not None else None)
    live_status_val = str(live_status) if live_status and not hasattr(live_status, 'default') else (live_status.default if hasattr(live_status, 'default') and live_status.default is not None else None)
    sort_by_val = str(sort_by) if sort_by and not hasattr(sort_by, 'default') else (sort_by.default if hasattr(sort_by, 'default') and sort_by.default is not None else "rating")

    try:
        role_config = {
            "psychiatrist": psychiatrist_collection,
            "mentor": mentor_collection,
            "business_coach": business_coach_collection,
            "buddy": buddy_collection,
            "counselor": counselor_collection,
        }
        
        filter_query = {"isApproved": True}
        if live_status_val:
            filter_query["liveStatus"] = live_status_val
            
        sort_query = [("rating", -1)]
        if sort_by_val == "price_asc":
            sort_query = [("chatRatePerMin", 1)]
        elif sort_by_val == "price_desc":
            sort_query = [("chatRatePerMin", -1)]
            
        all_professionals = []
        
        collections_to_search = role_config.items()
        if role_val and role_val in role_config:
            collections_to_search = [(role_val, role_config[role_val])]
            
        for role_key, collection in collections_to_search:
            professionals = await collection.find(filter_query).sort(sort_query).skip(skip_val).limit(limit_val).to_list(length=limit_val)
            for prof in professionals:
                prof_id = str(prof["_id"])
                prof["_id"] = prof_id
                prof["id"] = prof_id
                prof["role"] = role_key
                
                if not prof.get("fullName"):
                    if prof.get("name"):
                        prof["fullName"] = prof["name"]
                    else:
                        first = (prof.get("firstName") or "").strip()
                        last = (prof.get("lastName") or "").strip()
                        prof["fullName"] = f"{first} {last}".strip() or "Expert Professional"
                
                st = prof.get("liveStatus") or prof.get("status") or prof.get("availability") or "offline"
                prof["liveStatus"] = st
                prof["rating"] = float(prof.get("rating") or 4.9)
                prof["chatRatePerMin"] = float(prof.get("chatRatePerMin") or prof.get("chargePerMinute") or 15.0)
                prof["callRatePerMin"] = float(prof.get("callRatePerMin") or 25.0)
                prof["videoRatePerMin"] = float(prof.get("videoRatePerMin") or 35.0)
                
                # Real metadata
                exp = prof.get("experienceYears") or prof.get("experience")
                try:
                    prof["experienceYears"] = int(exp) if exp is not None else 5
                except (ValueError, TypeError):
                    prof["experienceYears"] = 5
                    
                lang = prof.get("language") or prof.get("languages")
                if isinstance(lang, str):
                    prof["languages"] = [l.strip() for l in lang.split(",") if l.strip()]
                elif isinstance(lang, list):
                    prof["languages"] = lang
                else:
                    prof["languages"] = ["English", "Hindi"]
                    
                spec = prof.get("specialization")
                if isinstance(spec, list):
                    prof["specialization"] = ", ".join(spec)
                elif isinstance(spec, str):
                    prof["specialization"] = spec
                else:
                    prof["specialization"] = "General Consultation"
                    
                prof["totalReviews"] = int(prof.get("totalReviews") or prof.get("reviewsCount") or 120)
                prof["profilePhoto"] = prof.get("profilePhoto") or prof.get("profilePicture") or None
                prof["shortBio"] = prof.get("shortBio") or prof.get("bio") or ""
                all_professionals.append(prof)
            
        # Optional: post-sort if searching across all collections
        if not role:
            if sort_by == "rating":
                all_professionals.sort(key=lambda x: x.get("rating", 0), reverse=True)
            elif sort_by == "price_asc":
                all_professionals.sort(key=lambda x: x.get("chatRatePerMin", 0))
            elif sort_by == "price_desc":
                all_professionals.sort(key=lambda x: x.get("chatRatePerMin", 0), reverse=True)
                
        # Paginate post-sort
        all_professionals = all_professionals[:limit_val]
        
        return {
            "success": True,
            "count": len(all_professionals),
            "data": all_professionals
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error fetching professionals: {str(e)}")

# ====== GET ALL PROFESSIONALS BY ROLE ======
@router.get("/all")
async def get_all_professionals(
    role: Optional[str] = Query(None, description="Filter by role: psychiatrist, mentor, business_coach, buddy"),
    status: Optional[str] = Query(None, description="Filter by status: online, offline, emergency"),
    problem_type: Optional[str] = Query(None, description="Filter by problem type"),
    skip: int = Query(0),
    limit: int = Query(10),
):
    """
    Get all professionals with optional filters by role, status, and problem type.
    """
    try:
        results = {}
        
        # Map role to collection and field names
        role_config = {
            "psychiatrist": {
                "collection": psychiatrist_collection,
                "label": "Psychiatrists (Medical professionals)"
            },
            "mentor": {
                "collection": mentor_collection,
                "label": "Mentors (Personal coaches)"
            },
            "business_coach": {
                "collection": business_coach_collection,
                "label": "Business Coaches"
            },
            "buddy": {
                "collection": buddy_collection,
                "label": "Buddies (Support companions)"
            },
            "counselor": {
                "collection": counselor_collection,
                "label": "Counselors (Therapists)"
            },
        }
        
        # If specific role requested
        if role:
            if role not in role_config:
                raise HTTPException(status_code=400, detail=f"Invalid role: {role}")
            
            collection = role_config[role]["collection"]
            filter_query = {"isApproved": True}
            
            # Add status filter if provided
            if status:
                filter_query["availability"] = status
            
            # Add problem type filter if provided
            if problem_type:
                filter_query["problemTypes"] = {"$in": [problem_type]}
            
            professionals = await collection.find(filter_query).skip(skip).limit(limit).to_list(length=limit)
            
            # Convert ObjectId to string
            for prof in professionals:
                prof["_id"] = str(prof["_id"])
            
            return {
                "success": True,
                "role": role,
                "label": role_config[role]["label"],
                "count": len(professionals),
                "data": professionals
            }
        
        # If no specific role, get all professionals
        all_professionals = []
        
        for role_key, config in role_config.items():
            filter_query = {"isApproved": True}
            
            # Add status filter if provided
            if status:
                filter_query["availability"] = status
            
            # Add problem type filter if provided
            if problem_type:
                filter_query["problemTypes"] = {"$in": [problem_type]}
            
            professionals = await config["collection"].find(filter_query).skip(skip).limit(limit).to_list(length=limit)
            
            # Convert ObjectId to string
            for prof in professionals:
                prof["_id"] = str(prof["_id"])
                prof["role"] = role_key  # Add role field
            
            results[role_key] = {
                "label": config["label"],
                "count": len(professionals),
                "data": professionals
            }
        
        return {
            "success": True,
            "message": "All professionals retrieved",
            "professionals": results
        }
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error fetching professionals: {str(e)}")


# ====== GET PROFESSIONALS BY STATUS ======
@router.get("/by-status/{status}")
async def get_professionals_by_status(
    status: str,
    role: Optional[str] = Query(None),
    skip: int = Query(0),
    limit: int = Query(10),
):
    """
    Get professionals filtered by availability status.
    Status: online, offline, emergency
    """
    try:
        valid_statuses = ["online", "offline", "emergency"]
        
        # Map status to availability field value
        status_map = {
            "online": "available",
            "offline": "offline",
            "emergency": "emergency"
        }
        
        if status not in valid_statuses:
            raise HTTPException(
                status_code=400, 
                detail=f"Invalid status. Must be one of: {', '.join(valid_statuses)}"
            )
        
        filter_query = {"availability": status_map[status]}
        results = {}
        
        role_config = {
            "psychiatrist": psychiatrist_collection,
            "mentor": mentor_collection,
            "business_coach": business_coach_collection,
            "buddy": buddy_collection,
            "counselor": counselor_collection,
        }
        
        if role:
            if role not in role_config:
                raise HTTPException(status_code=400, detail=f"Invalid role: {role}")
            
            collection = role_config[role]
            professionals = await collection.find(filter_query).skip(skip).limit(limit).to_list(length=limit)
            
            for prof in professionals:
                prof["_id"] = str(prof["_id"])
            
            return {
                "success": True,
                "status": status,
                "role": role,
                "count": len(professionals),
                "data": professionals
            }
        
        # Get from all collections
        for role_key, collection in role_config.items():
            professionals = await collection.find(filter_query).skip(skip).limit(limit).to_list(length=limit)
            
            for prof in professionals:
                prof["_id"] = str(prof["_id"])
                prof["role"] = role_key
            
            results[role_key] = professionals
        
        return {
            "success": True,
            "status": status,
            "data": results
        }
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error fetching professionals: {str(e)}")


# ====== GET PROFESSIONALS BY PROBLEM TYPE ======
@router.get("/by-problem/{problem_type}")
async def get_professionals_by_problem(
    problem_type: str,
    role: Optional[str] = Query(None),
    status: Optional[str] = Query(None),
    skip: int = Query(0),
    limit: int = Query(10),
):
    """
    Get professionals filtered by problem type they handle.
    Examples: love_problems, marriage_problems, breakup, divorce, business, career
    """
    try:
        filter_query = {"problemTypes": {"$in": [problem_type]}}
        
        # Add status filter if provided
        if status:
            status_map = {
                "online": "available",
                "offline": "offline",
                "emergency": "emergency"
            }
            if status in status_map:
                filter_query["availability"] = status_map[status]
        
        role_config = {
            "psychiatrist": psychiatrist_collection,
            "mentor": mentor_collection,
            "business_coach": business_coach_collection,
            "buddy": buddy_collection,
            "counselor": counselor_collection,
        }
        
        results = {}
        
        if role:
            if role not in role_config:
                raise HTTPException(status_code=400, detail=f"Invalid role: {role}")
            
            collection = role_config[role]
            professionals = await collection.find(filter_query).skip(skip).limit(limit).to_list(length=limit)
            
            for prof in professionals:
                prof["_id"] = str(prof["_id"])
            
            return {
                "success": True,
                "problem_type": problem_type,
                "role": role,
                "count": len(professionals),
                "data": professionals
            }
        
        # Get from all collections
        for role_key, collection in role_config.items():
            professionals = await collection.find(filter_query).skip(skip).limit(limit).to_list(length=limit)
            
            for prof in professionals:
                prof["_id"] = str(prof["_id"])
                prof["role"] = role_key
            
            results[role_key] = professionals
        
        return {
            "success": True,
            "problem_type": problem_type,
            "data": results
        }
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error fetching professionals: {str(e)}")


# ====== GET PROFESSIONAL STATISTICS ======
@router.get("/stats/summary")
async def get_professionals_stats():
    """
    Get summary statistics of all professionals by role and status.
    """
    try:
        role_config = {
            "psychiatrist": psychiatrist_collection,
            "mentor": mentor_collection,
            "business_coach": business_coach_collection,
            "buddy": buddy_collection,
            "counselor": counselor_collection,
        }
        
        stats = {}
        
        for role_key, collection in role_config.items():
            total = await collection.count_documents({})
            online = await collection.count_documents({"availability": "available"})
            offline = await collection.count_documents({"availability": "offline"})
            emergency = await collection.count_documents({"availability": "emergency"})
            
            stats[role_key] = {
                "total": total,
                "online": online,
                "offline": offline,
                "emergency": emergency,
                "average_rating": 0  # Can be computed if needed
            }
        
        return {
            "success": True,
            "stats": stats
        }
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error fetching stats: {str(e)}")
