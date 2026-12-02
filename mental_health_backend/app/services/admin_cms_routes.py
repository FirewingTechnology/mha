from fastapi import APIRouter, Depends, HTTPException, Body
from datetime import datetime, timezone
from typing import Dict, Any, List
from bson import ObjectId
from app.database.mongo import db, cms_blogs, cms_faqs, cms_resources
from app.utils.dependencies import get_current_user
from pymongo import DESCENDING

router = APIRouter(prefix="/api/admin/cms", tags=["Admin Content CMS"])

def get_admin(current_user: dict = Depends(get_current_user)):
    if current_user.get("role") not in ["admin", "super_admin", "content_admin"]:
        raise HTTPException(status_code=403, detail="Content Admin access required")
    return current_user

# ---------------------------------------------------------
# BLOGS
# ---------------------------------------------------------
@router.get("/blogs")
async def get_blogs(admin: dict = Depends(get_admin)):
    try:
        blogs = await cms_blogs.find({}).sort("createdAt", DESCENDING).to_list(length=100)
        for b in blogs:
            b["_id"] = str(b["_id"])
        return {"success": True, "data": blogs}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.post("/blog")
async def create_blog(payload: dict = Body(...), admin: dict = Depends(get_admin)):
    try:
        now = datetime.now(timezone.utc)
        doc = {
            "title": payload.get("title"),
            "content": payload.get("content"),
            "category": payload.get("category", "General"),
            "authorId": admin.get("userId"),
            "status": payload.get("status", "DRAFT"),
            "views": 0,
            "reads": 0,
            "createdAt": now,
            "updatedAt": now
        }
        res = await cms_blogs.insert_one(doc)
        return {"success": True, "blogId": str(res.inserted_id)}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.delete("/blog/{blog_id}")
async def delete_blog(blog_id: str, admin: dict = Depends(get_admin)):
    try:
        res = await cms_blogs.delete_one({"_id": ObjectId(blog_id)})
        if res.deleted_count == 0:
            raise HTTPException(status_code=404, detail="Blog not found")
        return {"success": True, "message": "Blog deleted"}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# ---------------------------------------------------------
# FAQs
# ---------------------------------------------------------
@router.get("/faqs")
async def get_faqs(admin: dict = Depends(get_admin)):
    try:
        faqs = await cms_faqs.find({}).sort("createdAt", DESCENDING).to_list(length=100)
        for f in faqs:
            f["_id"] = str(f["_id"])
        return {"success": True, "data": faqs}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.post("/faq")
async def create_faq(payload: dict = Body(...), admin: dict = Depends(get_admin)):
    try:
        now = datetime.now(timezone.utc)
        doc = {
            "question": payload.get("question"),
            "answer": payload.get("answer"),
            "category": payload.get("category", "General"),
            "createdAt": now,
            "updatedAt": now
        }
        res = await cms_faqs.insert_one(doc)
        return {"success": True, "faqId": str(res.inserted_id)}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
