from fastapi import APIRouter, Depends, HTTPException, BackgroundTasks
from typing import Dict, Any, List
from datetime import datetime
from bson import ObjectId
from app.database.mongo import db, session_summaries_collection
from app.models.phase6_schemas import SessionSummaryBase
from app.utils.dependencies import get_current_user

router = APIRouter(prefix="/api/ai/consultation", tags=["AI Consultation Engine"])

@router.post("/intake")
async def generate_pre_consultation_context(
    expert_id: str,
    answers: Dict[str, str], # Dynamic dictionary of user answers (e.g. language, urgency, topic)
    current_user: dict = Depends(get_current_user)
):
    """
    Called BEFORE a live session begins.
    AI generates a quick summary of the user's intent to display to the professional.
    """
    user_id = current_user.get("userId") or str(current_user.get("_id"))
    
    # Mocking LLM API Call: Constructing summary from answers
    topic = answers.get("topic", "General Consultation")
    urgency = answers.get("urgency", "Normal")
    
    ai_generated_summary = f"User is seeking advice regarding {topic}. The urgency is marked as {urgency}. Prepare accordingly."
    
    # In production, this context can be saved to Redis mapped to the user_id, 
    # and then fetched by the Professional when the call rings.
    # For now, we return it so the frontend can send it via Socket.IO
    return {
        "success": True,
        "expertId": expert_id,
        "contextSummary": ai_generated_summary
    }

async def generate_post_session_summary_task(session_id: str, expert_id: str, user_id: str):
    """
    Background Task: Connects to LLM (e.g., OpenAI) to summarize the chat transcript or audio transcription.
    """
    # 1. Fetch transcript from DB if available (Mocked here)
    # 2. Call OpenAI API (Mocked here)
    mocked_ai_summary = "The session went well. Discussed career goals and anxiety management."
    action_items = ["Practice deep breathing", "Update resume"]
    risk_flags = []
    
    summary_doc = {
        "sessionId": session_id,
        "expertId": expert_id,
        "userId": user_id,
        "aiSummary": mocked_ai_summary,
        "actionItems": action_items,
        "moodTrend": "Positive",
        "riskFlags": risk_flags,
        "expertEdited": False,
        "createdAt": datetime.utcnow()
    }
    
    await session_summaries_collection.insert_one(summary_doc)
    print(f"[BACKGROUND] AI Summary generated for session {session_id}")

@router.post("/post-session/{session_id}")
async def trigger_post_session_summary(
    session_id: str,
    expert_id: str,
    background_tasks: BackgroundTasks,
    current_user: dict = Depends(get_current_user)
):
    """
    Called after a live session concludes to trigger the AI summary generation.
    """
    user_id = current_user.get("userId") or str(current_user.get("_id"))
    
    # Offload the heavy LLM call to a background task
    background_tasks.add_task(generate_post_session_summary_task, session_id, expert_id, user_id)
    
    return {
        "success": True,
        "message": "AI is generating the session summary in the background."
    }

@router.get("/summary/{session_id}")
async def get_session_summary(
    session_id: str,
    current_user: dict = Depends(get_current_user),
):
    """
    Fetches the generated session summary for the session participants or admin.
    """
    summary = await session_summaries_collection.find_one({"sessionId": session_id})
    if not summary:
        raise HTTPException(status_code=404, detail="Summary not found or still generating.")

    role = (current_user.get("role") or "").lower()
    if role != "admin":
        db_user = current_user.get("db_user") or {}
        caller_ids = {
            str(v)
            for v in (
                current_user.get("userId"),
                current_user.get("roleUserId"),
                current_user.get("_id"),
                db_user.get("userId"),
                db_user.get("patientId"),
                db_user.get("doctorId"),
                db_user.get("counselorId"),
                db_user.get("_id"),
            )
            if v
        }
        participants = {str(summary.get("userId")), str(summary.get("expertId"))}
        if not (caller_ids & participants):
            raise HTTPException(status_code=403, detail="Not authorized to access this consultation summary")

    summary["_id"] = str(summary["_id"])
    return {"success": True, "data": summary}
